import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../properties/domain/entities/property.dart';
import '../../../properties/domain/repositories/property_repository.dart';
import '../../../bookings/domain/repositories/booking_repository.dart';

class BookingPage extends StatefulWidget {
  final String propertyId;
  final VoidCallback onSuccess;
  final VoidCallback onBack;

  const BookingPage({
    super.key,
    required this.propertyId,
    required this.onSuccess,
    required this.onBack,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  // Use DI-injected repositories
  final PropertyRepository _propertyRepo = sl<PropertyRepository>();
  final BookingRepository _bookingRepo = sl<BookingRepository>();

  PropertyEntity? _property;
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  final TextEditingController _noteController = TextEditingController();
  bool _isLoading = false;
  bool _isSubmitting = false;

  final List<String> _timeSlots = [
    '9:00 AM - 11:00 AM',
    '11:00 AM - 1:00 PM',
    '1:00 PM - 3:00 PM',
    '3:00 PM - 5:00 PM',
    '5:00 PM - 7:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    _loadProperty();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadProperty() async {
    setState(() => _isLoading = true);
    final result = await _propertyRepo.getPropertyById(widget.propertyId);
    if (mounted) {
      setState(() {
        _property = result.fold((_) => null, (p) => p);
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (_selectedDate == null || _selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date and time slot')),
      );
      return;
    }

    // Check auth state
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticatedState) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to book a viewing'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await _bookingRepo.createBooking(
      propertyId: widget.propertyId,
      propertyTitle: _property?.title ?? '',
      propertyImage: _property?.primaryImage,
      agentId: _property?.agentId ?? 'agent_001',
      agentName: _property?.agentName ?? 'Scout Agent',
      scheduledDate: _selectedDate!,
      timeSlot: _selectedTimeSlot!,
      notes: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );
    if (mounted) {
      setState(() => _isSubmitting = false);
      result.fold(
        (failure) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
        ),
        (_) => _showSuccessDialog(),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.large)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 44),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Booking Confirmed!', style: AppTextStyles.headingMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your viewing has been scheduled for ${AppFormatters.formatDate(_selectedDate!)} at $_selectedTimeSlot',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(label: 'View My Bookings', onPressed: () {
                Navigator.of(context).pop();
                widget.onSuccess();
              }),
              const SizedBox(height: AppSpacing.sm),
              AppOutlineButton(label: 'Done', onPressed: () {
                Navigator.of(context).pop();
                widget.onBack();
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book a Viewing'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: widget.onBack,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryDark))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Property preview
                  if (_property != null)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.border, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.small),
                            child: Image.network(
                              _property!.primaryImage,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 70,
                                height: 70,
                                color: AppColors.backgroundTertiary,
                                child: const Icon(Icons.home_rounded, color: AppColors.textTertiary),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _property!.title,
                                  style: AppTextStyles.headingSmall.copyWith(fontSize: 14),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _property!.isForRent
                                      ? AppFormatters.formatRentPrice(_property!.price)
                                      : AppFormatters.formatPrice(_property!.price),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: AppSpacing.xl),

                  // Date picker
                  Text('Select Date', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: CalendarDatePicker(
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now().add(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                      onDateChanged: (date) => setState(() => _selectedDate = date),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Time slots
                  Text('Select Time Slot', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: _timeSlots.map((slot) {
                      final isSelected = _selectedTimeSlot == slot;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedTimeSlot = slot),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryDark : AppColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryDark : AppColors.border,
                            ),
                          ),
                          child: Text(
                            slot,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Note
                  Text('Add Note (Optional)', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Any specific requirements or questions?',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Summary
                  if (_selectedDate != null && _selectedTimeSlot != null)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Booking Summary', style: AppTextStyles.headingSmall.copyWith(fontSize: 15)),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(label: 'Date', value: AppFormatters.formatDate(_selectedDate!)),
                          _SummaryRow(label: 'Time', value: _selectedTimeSlot!),
                          if (_property != null)
                            _SummaryRow(label: 'Agent', value: _property!.agentName),
                        ],
                      ),
                    ),

                  const SizedBox(height: AppSpacing.xl),

                  PrimaryButton(
                    label: 'Confirm Booking',
                    onPressed: _confirmBooking,
                    isLoading: _isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Text(value, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
