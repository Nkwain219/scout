import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/domain/repositories/booking_repository.dart';

class BookingsPage extends StatefulWidget {
  final String userId;

  const BookingsPage({super.key, required this.userId});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // Use DI-injected Firebase booking repository
  final BookingRepository _repo = sl<BookingRepository>();
  List<BookingEntity> _bookings = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Get the actual user ID from auth state
    final authState = context.read<AuthBloc>().state;
    final userId = authState is AuthAuthenticatedState
        ? authState.user.id
        : widget.userId;

    if (userId == 'guest') {
      setState(() {
        _bookings = [];
        _isLoading = false;
      });
      return;
    }

    final result = await _repo.getUserBookings(userId);
    if (mounted) {
      setState(() {
        result.fold(
          (failure) {
            _error = failure.message;
            _bookings = [];
          },
          (b) => _bookings = b,
        );
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Cancel', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await _repo.cancelBooking(bookingId, reason: 'Cancelled by user');
    if (mounted) {
      result.fold(
        (failure) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
        ),
        (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Booking cancelled successfully')),
          );
          _loadBookings();
        },
      );
    }
  }

  List<BookingEntity> get _upcoming =>
      _bookings.where((b) => b.isUpcoming).toList();
  List<BookingEntity> get _past =>
      _bookings.where((b) => b.isCompleted || (!b.isUpcoming && !b.isCancelled)).toList();
  List<BookingEntity> get _cancelled =>
      _bookings.where((b) => b.isCancelled).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Bookings'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: _isLoading
          ? const BookingListShimmer()
          : _error != null
              ? ErrorStateWidget(message: _error!, onRetry: _loadBookings)
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _BookingList(
                      bookings: _upcoming,
                      onRefresh: _loadBookings,
                      onCancel: _cancelBooking,
                    ),
                    _BookingList(
                      bookings: _past,
                      onRefresh: _loadBookings,
                      onCancel: null,
                    ),
                    _BookingList(
                      bookings: _cancelled,
                      onRefresh: _loadBookings,
                      onCancel: null,
                    ),
                  ],
                ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingEntity> bookings;
  final VoidCallback onRefresh;
  final void Function(String bookingId)? onCancel;

  const _BookingList({
    required this.bookings,
    required this.onRefresh,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyStateWidget(
        title: 'No Bookings',
        subtitle: "You don't have any bookings in this category",
        icon: Icons.calendar_today_outlined,
        ctaLabel: 'Browse Properties',
        onCtaTap: () {},
      );
    }
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppColors.primaryDark,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: bookings.length,
        itemBuilder: (context, index) => _BookingCard(
          booking: bookings[index],
          onCancel: onCancel,
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingEntity booking;
  final void Function(String bookingId)? onCancel;

  const _BookingCard({required this.booking, this.onCancel});

  Color get _statusColor {
    switch (booking.status) {
      case BookingStatus.pending:
        return AppColors.warning;
      case BookingStatus.confirmed:
        return AppColors.success;
      case BookingStatus.cancelled:
        return AppColors.error;
      case BookingStatus.completed:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border, width: 0.5),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header with status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppFormatters.formatDate(booking.scheduledDate),
                  style: AppTextStyles.headingSmall.copyWith(fontSize: 15, color: AppColors.primaryDark),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    booking.statusLabel,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: _statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.propertyTitle,
                  style: AppTextStyles.headingSmall.copyWith(fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 14, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Text(booking.timeSlot, style: AppTextStyles.bodySmall),
                    const SizedBox(width: AppSpacing.md),
                    const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        booking.agentName,
                        style: AppTextStyles.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (booking.isUpcoming && onCancel != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppOutlineButton(
                          label: 'Cancel',
                          onPressed: () => onCancel!(booking.id),
                          borderColor: AppColors.error,
                          textColor: AppColors.error,
                          isFullWidth: false,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Contact Agent',
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ],
                if (booking.isCancelled && booking.cancelReason != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Reason: ${booking.cancelReason}',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
