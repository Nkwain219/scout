import 'package:equatable/equatable.dart';

enum BookingStatus { pending, confirmed, cancelled, completed }

class BookingEntity extends Equatable {
  final String id;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final String propertyId;
  final String propertyTitle;
  final String? propertyImage;
  final String agentId;
  final String agentName;
  final DateTime scheduledDate;
  final String timeSlot;
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;

  const BookingEntity({
    required this.id,
    required this.customerId,
    required this.customerName,
    this.customerPhone,
    required this.propertyId,
    required this.propertyTitle,
    this.propertyImage,
    required this.agentId,
    required this.agentName,
    required this.scheduledDate,
    required this.timeSlot,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.cancelledAt,
    this.cancelReason,
  });

  bool get isPending => status == BookingStatus.pending;
  bool get isConfirmed => status == BookingStatus.confirmed;
  bool get isCancelled => status == BookingStatus.cancelled;
  bool get isCompleted => status == BookingStatus.completed;
  bool get isUpcoming =>
      (isPending || isConfirmed) && scheduledDate.isAfter(DateTime.now());

  String get statusLabel {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
    }
  }

  @override
  List<Object?> get props => [id, customerId, propertyId, scheduledDate, status];
}
