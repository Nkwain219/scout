import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

class PropertyBookingsPage extends StatefulWidget {
  final String propertyId;
  final String propertyTitle;

  const PropertyBookingsPage({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
  });

  @override
  State<PropertyBookingsPage> createState() => _PropertyBookingsPageState();
}

class _PropertyBookingsPageState extends State<PropertyBookingsPage> {
  final BookingRepository _repo = sl<BookingRepository>();
  List<BookingEntity> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    final result = await _repo.getBookingsForProperty(widget.propertyId);
    if (mounted) {
      setState(() {
        _bookings = result.fold((_) => [], (b) => b);
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(String bookingId, BookingStatus status) async {
    await _repo.updateBookingStatus(bookingId, status);
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bookings', style: AppTextStyles.headingSmall),
            Text(widget.propertyTitle, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? const EmptyStateWidget(
                  title: 'No Bookings Yet',
                  subtitle: 'This property has no viewing requests.',
                  icon: Icons.calendar_today_rounded,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _bookings.length,
                  itemBuilder: (context, index) {
                    final booking = _bookings[index];
                    return _BookingCard(
                      booking: booking,
                      onAccept: () => _updateStatus(booking.id, BookingStatus.confirmed),
                      onDecline: () => _updateStatus(booking.id, BookingStatus.cancelled),
                    );
                  },
                ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingEntity booking;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _BookingCard({
    required this.booking,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (booking.status) {
      BookingStatus.confirmed => AppColors.success,
      BookingStatus.pending => AppColors.accentGold,
      BookingStatus.cancelled => AppColors.error,
      BookingStatus.completed => AppColors.textSecondary,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppFormatters.formatDate(booking.scheduledDate),
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Text(
                  booking.status.name.toUpperCase(),
                  style: AppTextStyles.caption.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(booking.timeSlot, style: AppTextStyles.bodyMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(booking.customerName, style: AppTextStyles.bodyMedium),
            ],
          ),
          if (booking.customerPhone != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 16, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(booking.customerPhone!, style: AppTextStyles.bodyMedium),
              ],
            ),
          ],
          if (booking.notes != null && booking.notes!.isNotEmpty) ...[
             const SizedBox(height: AppSpacing.md),
             Text('Note:', style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
             Text(booking.notes!, style: AppTextStyles.bodySmall),
          ],
          
          if (booking.status == BookingStatus.pending) ...[
            const Divider(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
