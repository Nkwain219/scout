import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../domain/entities/property.dart';
import 'dart:io';
import '../../../../core/services/image_upload_service.dart';
import '../../domain/repositories/property_repository.dart';

class AddPropertyPage extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onSuccess;

  const AddPropertyPage({
    super.key,
    required this.onBack,
    required this.onSuccess,
  });

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _error;
  List<File> _selectedImages = [];

  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _streetController = TextEditingController();

  PropertyType _propertyType = PropertyType.apartment;
  ListingType _listingType = ListingType.rent;
  String _selectedCity = 'Bamenda';

  static const _cities = ['Bamenda', 'Douala', 'Yaoundé', 'Buea', 'Limbe', 'Bafoussam'];
  static const _camRegions = {
    'Bamenda': 'North West Region',
    'Douala': 'Littoral Region',
    'Yaoundé': 'Centre Region',
    'Buea': 'South West Region',
    'Limbe': 'South West Region',
    'Bafoussam': 'West Region',
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final result = await sl<ImageUploadService>().pickMultipleImages();
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
      ),
      (images) => setState(() => _selectedImages.addAll(images)),
    );
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      setState(() => _error = 'Please add at least one photo of the property.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      setState(() {
        _isSaving = false;
        _error = 'You must be logged in to add a listing.';
      });
      return;
    }

    try {
      final user = authState.user;
      final propertyId = const Uuid().v4();
      
      // Upload images first
      final imageUploadResult = await sl<ImageUploadService>().uploadPropertyImages(
        images: _selectedImages,
        propertyId: propertyId,
      );

      final List<String> imageUrls = imageUploadResult.fold(
        (failure) {
          setState(() {
            _isSaving = false;
            _error = 'Image upload failed: ${failure.message}';
          });
          return [];
        },
        (urls) => urls,
      );

      if (imageUrls.isEmpty) return;

      final price = double.tryParse(_priceController.text.replaceAll(',', '')) ?? 0;
      final bedrooms = int.tryParse(_bedroomsController.text) ?? 0;
      final bathrooms = int.tryParse(_bathroomsController.text) ?? 0;

      final property = PropertyEntity(
        id: propertyId,
        agentId: user.id,
        agentName: user.name,
        agentAvatar: user.avatar,
        agentRating: 0,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        propertyType: _propertyType,
        listingType: _listingType,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        sqft: 0,
        yearBuilt: DateTime.now().year,
        parkingSpaces: 0,
        address: PropertyAddress(
          street: _streetController.text.trim(),
          city: _selectedCity,
          state: _camRegions[_selectedCity] ?? 'Cameroon',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 0,
        longitude: 0,
        images: imageUrls,
        primaryImage: imageUrls.first,
        amenities: const [],
        status: PropertyStatus.active,
        views: 0,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 12:00 PM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = sl<PropertyRepository>();
      final result = await repo.addProperty(property);
      if (!mounted) return;

      result.fold(
        (failure) => setState(() {
          _isSaving = false;
          _error = failure.message;
        }),
        (_) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Listing added successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          widget.onSuccess();
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = 'An unexpected error occurred: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBack,
        ),
        title: Text('New Listing', style: AppTextStyles.headingSmall),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               // ── Photos ──────────────────────────────────────────────────
              Text('Property Photos', style: AppTextStyles.headingSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Add at least one photo. The first photo will be the cover.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: AppSpacing.md),
              
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 120,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                            border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_a_photo_outlined, size: 32, color: AppColors.primaryDark),
                              const SizedBox(height: AppSpacing.xs),
                              Text('Add Photos', style: AppTextStyles.caption.copyWith(color: AppColors.primaryDark)),
                            ],
                          ),
                        ),
                      );
                    }
                    
                    final imageIndex = index - 1;
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          child: Image.file(
                            _selectedImages[imageIndex],
                            width: 160,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(imageIndex),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                        if (imageIndex == 0)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              color: Colors.black54,
                              child: Text(
                                'Cover',
                                style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Listing Type ────────────────────────────────────────────
              Text('Listing Type', style: AppTextStyles.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  _TypeChip(
                    label: 'For Rent',
                    selected: _listingType == ListingType.rent,
                    onTap: () => setState(() => _listingType = ListingType.rent),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _TypeChip(
                    label: 'For Sale',
                    selected: _listingType == ListingType.sale,
                    onTap: () => setState(() => _listingType = ListingType.sale),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Property Type ────────────────────────────────────────────
              Text('Property Type', style: AppTextStyles.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: PropertyType.values.map((t) {
                  return _TypeChip(
                    label: t.name[0].toUpperCase() + t.name.substring(1),
                    selected: _propertyType == t,
                    onTap: () => setState(() => _propertyType = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Basic Info ───────────────────────────────────────────────
              Text('Basic Information', style: AppTextStyles.headingSmall),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _titleController,
                label: 'Property Title',
                hint: 'e.g. 3-Bedroom Flat – Nkwen, Bamenda',
                prefixIcon: const Icon(Icons.home_outlined),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Describe the property in detail...',
                prefixIcon: const Icon(Icons.description_outlined),
                maxLines: 4,
                validator: (v) => (v == null || v.trim().length < 20)
                    ? 'Please write at least 20 characters'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _priceController,
                label: _listingType == ListingType.rent
                    ? 'Monthly Rent (FCFA)'
                    : 'Sale Price (FCFA)',
                hint: _listingType == ListingType.rent ? 'e.g. 150000' : 'e.g. 25000000',
                prefixIcon: const Icon(Icons.monetization_on_outlined),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Price is required';
                  final p = double.tryParse(v.replaceAll(',', ''));
                  if (p == null || p <= 0) return 'Enter a valid price';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Location ─────────────────────────────────────────────────
              Text('Location', style: AppTextStyles.headingSmall),
              const SizedBox(height: AppSpacing.md),

              // City dropdown
              DropdownButtonFormField<String>(
                value: _selectedCity,
                decoration: InputDecoration(
                  labelText: 'City',
                  prefixIcon: const Icon(Icons.location_city_outlined),
                  filled: true,
                  fillColor: AppColors.backgroundSecondary,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCity = v ?? 'Bamenda'),
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _streetController,
                label: 'Street / Neighbourhood',
                hint: 'e.g. Mile 4 Nkwen, Up Station',
                prefixIcon: const Icon(Icons.signpost_outlined),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null,
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Details ──────────────────────────────────────────────────
              Text('Property Details', style: AppTextStyles.headingSmall),
              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _bedroomsController,
                      label: 'Bedrooms',
                      hint: '3',
                      prefixIcon: const Icon(Icons.bed_outlined),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      controller: _bathroomsController,
                      label: 'Bathrooms',
                      hint: '2',
                      prefixIcon: const Icon(Icons.bathtub_outlined),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Text(
                    _error!,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              PrimaryButton(
                label: _isSaving ? 'Publishing...' : 'Publish Listing',
                onPressed: _isSaving ? null : _submit,
                isLoading: _isSaving,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
