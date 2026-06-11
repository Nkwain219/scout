import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/image_upload_service.dart';
import 'package:image_picker/image_picker.dart';
import '../../../profile/presentation/pages/terms_page.dart';
import '../../domain/entities/user.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SignupPage extends StatefulWidget {
  final VoidCallback onLogin;
  final UserRole initialRole;

  const SignupPage({super.key, required this.onLogin, required this.initialRole});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _pageController = PageController();
  int _currentStep = 0;
  
  // Form Keys
  final _step1Key = GlobalKey<FormState>();

  // Controllers - Step 1
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late UserRole _selectedRole;
  bool _agreedToTerms = false;

  // State - Step 2 (Location - All Roles)
  LatLng? _selectedLocation;
  String _selectedAddress = '';
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  bool _isLoadingLocation = false;

  // State - Step 3 (Agent: Verification)
  File? _idFront;
  File? _idBack;
  File? _selfie;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pageController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      // Check T&C FIRST so the user gets the right error message
      if (!_agreedToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please agree to the Terms & Privacy Policy to continue')),
        );
        return;
      }
      if (!_step1Key.currentState!.validate()) return;
      _goToStep(1);
    } else if (_currentStep == 1) {
      if (_selectedLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your location on the map')),
        );
        return;
      }
      
      if (_selectedRole == UserRole.customer) {
        _submit();
      } else {
        _goToStep(2);
      }
    } else {
      _submit();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // ─── Step 2 Logic: Customer Location ──────────────────────────────────────

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Location permissions are denied';
      }
      
      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      final position = await Geolocator.getCurrentPosition();
      final latLng = LatLng(position.latitude, position.longitude);
      
      _updateLocation(latLng);
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 15));
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _updateLocation(LatLng latLng) async {
    setState(() {
      _selectedLocation = latLng;
      _markers = {
        Marker(
          markerId: const MarkerId('selected'),
          position: latLng,
        ),
      };
    });

    try {
      final placemarks = await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() => _selectedAddress = '${p.street}, ${p.subLocality}, ${p.locality}');
      }
    } catch (_) {
      // Ignore geocoding errors
    }
  }

  // ─── Step 3 Logic: Agent Verification ─────────────────────────────────────

  Future<void> _pickImage(String type) async {
    final service = sl<ImageUploadService>();
    final result = await service.pickImage(
      source: type == 'selfie' ? ImageSource.camera : ImageSource.gallery,
    );
    
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message))),
      (file) {
        if (file == null) return;
        setState(() {
          if (type == 'front') _idFront = file;
          else if (type == 'back') _idBack = file;
          else if (type == 'selfie') _selfie = file;
        });
      },
    );
  }

  Future<void> _submit() async {
    // Final Validation
    if (_selectedRole == UserRole.agent) {
      if (_idFront == null || _idBack == null || _selfie == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload all required verification documents')),
        );
        return;
      }
    }

    // Prepare data
    String? idFrontUrl, idBackUrl, selfieUrl;
    
    // Location Data for ALL users
    final locationData = {
      'lat': _selectedLocation!.latitude,
      'lng': _selectedLocation!.longitude,
      'address': _selectedAddress,
    };

    if (_selectedRole == UserRole.agent) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Creating account and uploading documents...')));
    }

    if (!mounted) return;
    setState(() => _isLoading = true);
    final bloc = context.read<AuthBloc>();
    bloc.add(AuthRegisterEvent(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      phone: '+237 ${_phoneController.text.trim()}',
      role: _selectedRole,
      idFront: _idFront,
      idBack: _idBack,
      selfie: _selfie,
      location: locationData,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthErrorState) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          } else if (state is AuthAuthenticatedState) {
            setState(() => _isLoading = false);
          }
        },
        child: SafeArea(
          child: Column(
            children: [
               _buildHeader(),
               Expanded(
                 child: PageView(
                   controller: _pageController,
                   physics: const NeverScrollableScrollPhysics(),
                   children: [
                     _buildStep1(),
                     _buildLocationStep(), // All roles used location now
                     if (_selectedRole == UserRole.agent) _buildVerificationStep(),
                   ],
                 ),
               ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final totalSteps = _selectedRole == UserRole.agent ? 3 : 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _previousStep,
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const Spacer(),
              Text('Step ${_currentStep + 1} of $totalSteps', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: (_currentStep + 1) / totalSteps,
            backgroundColor: AppColors.border,
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Form(
        key: _step1Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Create\nAccount', style: AppTextStyles.displayMedium),
            const SizedBox(height: AppSpacing.sm),
            Text('Enter your details to proceed as a ${_selectedRole == UserRole.agent ? "Real Estate Agent" : "Customer"}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.xl),
            
            AppTextField(
              label: 'Full Name', hint: 'John Doe',
              controller: _nameController, validator: AppValidators.name,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Email', hint: 'john@example.com',
              controller: _emailController, validator: AppValidators.email,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
             const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Phone', hint: '677 12 34 56',
              controller: _phoneController, validator: AppValidators.phone,
              prefixText: '+237 ',
              keyboardType: TextInputType.phone,
            ),
             const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Password', hint: 'Min 8 chars',
              controller: _passwordController, validator: AppValidators.password,
              obscureText: true, prefixIcon: const Icon(Icons.lock_outline),
            ),
             const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Confirm Password', hint: 'Repeat password',
              controller: _confirmPasswordController, 
              validator: AppValidators.confirmPassword(_passwordController.text),
              obscureText: true, prefixIcon: const Icon(Icons.lock_outline),
            ),
            const SizedBox(height: AppSpacing.md),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: _agreedToTerms,
                  onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      children: [
                        const TextSpan(text: 'I agree to the '),
                        TextSpan(
                          text: 'Terms & Privacy Policy',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryDark,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const TermsPage()),
                              );
                            },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            
            PrimaryButton(label: 'Next Step', onPressed: _nextStep),
            const SizedBox(height: AppSpacing.lg),
            Center(child: GestureDetector(
               onTap: widget.onLogin,
               child: Text('Already have an account? Sign In', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primaryDark)),
            )),
             const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationStep() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Location', style: AppTextStyles.displayMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('Pin your location to find homes near you.', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
        
        Expanded(
          child: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(5.9587, 10.1492), // Bamenda default
                  zoom: 13,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                markers: _markers,
                onMapCreated: (c) => _mapController = c,
                onTap: _updateLocation,
              ),
              Positioned(
                top: 16,
                right: 16,
                child: FloatingActionButton(
                  onPressed: _getCurrentLocation,
                  child: _isLoadingLocation ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.my_location),
                ),
              ),
              if (_selectedAddress.isNotEmpty)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 80,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black12)]),
                    child: Text(_selectedAddress, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ),
            ],
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: PrimaryButton(
            // If Agent, this is Step 2 -> Next. If Customer, Step 2 is Last -> Create Account.
            label: _selectedRole == UserRole.agent ? 'Next Step' : 'Create Account',
            onPressed: _selectedRole == UserRole.agent ? _nextStep : _submit,
            isLoading: _isLoading && _selectedRole == UserRole.customer,
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Verify\nIdentity', style: AppTextStyles.displayMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Please upload your ID card and a selfie.', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.xl),

          _UploadCard(
            title: 'ID Card (Front)',
            file: _idFront,
            onTap: () => _pickImage('front'),
          ),
          const SizedBox(height: AppSpacing.md),
          _UploadCard(
            title: 'ID Card (Back)',
            file: _idBack,
            onTap: () => _pickImage('back'),
          ),
          const SizedBox(height: AppSpacing.md),
          _UploadCard(
            title: 'Take a Selfie',
            file: _selfie,
            onTap: () => _pickImage('selfie'),
            isSelfie: true,
          ),
          const SizedBox(height: AppSpacing.xl),
          
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return PrimaryButton(
                label: 'Submit for Verification',
                onPressed: _submit,
                isLoading: _isLoading,
              );
            },
          ),
           const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _UploadCard extends StatelessWidget {
  final String title;
  final File? file;
  final VoidCallback onTap;
  final bool isSelfie;

  const _UploadCard({required this.title, this.file, required this.onTap, this.isSelfie = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        ),
        clipBehavior: Clip.antiAlias,
        child: file != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.file(file!, fit: BoxFit.cover),
                Container(color: Colors.black26),
                const Center(child: Icon(Icons.check_circle, color: Colors.white, size: 40)),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(isSelfie ? Icons.camera_front : Icons.add_a_photo, size: 40, color: AppColors.textTertiary),
                const SizedBox(height: AppSpacing.sm),
                Text(title, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              ],
            ),
      ),
    );
  }
}
