import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

/// Mock booking repository for development/demo
class MockBookingRepository implements BookingRepository {
  final List<BookingEntity> _bookings = [];

  @override
  Future<Either<Failure, BookingEntity>> createBooking({
    required String propertyId,
    required String propertyTitle,
    required String? propertyImage,
    required String agentId,
    required String agentName,
    required DateTime scheduledDate,
    required String timeSlot,
    String? notes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final booking = BookingEntity(
      id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
      customerId: 'user_001',
      customerName: 'John Doe',
      customerPhone: '+1 (555) 123-4567',
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      propertyImage: propertyImage,
      agentId: agentId,
      agentName: agentName,
      scheduledDate: scheduledDate,
      timeSlot: timeSlot,
      status: BookingStatus.pending,
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _bookings.add(booking);
    return Right(booking);
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getUserBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Return some sample bookings
    final sampleBookings = [
      BookingEntity(
        id: 'booking_001',
        customerId: userId,
        customerName: 'John Doe',
        propertyId: 'prop_001',
        propertyTitle: 'Stunning Modern Villa with Ocean Views',
        propertyImage: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=400',
        agentId: 'agent_001',
        agentName: 'Sarah Mitchell',
        scheduledDate: DateTime.now().add(const Duration(days: 3)),
        timeSlot: '2:00 PM - 4:00 PM',
        status: BookingStatus.confirmed,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      BookingEntity(
        id: 'booking_002',
        customerId: userId,
        customerName: 'John Doe',
        propertyId: 'prop_003',
        propertyTitle: 'Charming Craftsman Home in Beverly Hills',
        propertyImage: 'https://images.unsplash.com/photo-1568605114967-8130f3a36994?w=400',
        agentId: 'agent_001',
        agentName: 'Sarah Mitchell',
        scheduledDate: DateTime.now().subtract(const Duration(days: 5)),
        timeSlot: '10:00 AM - 12:00 PM',
        status: BookingStatus.completed,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
    return Right([..._bookings.where((b) => b.customerId == userId), ...sampleBookings]);
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getAgentBookings(String agentId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Sample pre-existing booking for demo
    final sampleAgentBookings = [
      BookingEntity(
        id: 'booking_003',
        customerId: 'user_002',
        customerName: 'Alice Johnson',
        customerPhone: '+237 677 000 001',
        propertyId: 'prop_001',
        propertyTitle: 'Spacious Family Villa – Mile 4 Nkwen',
        agentId: agentId,
        agentName: 'Nkeng Patrick',
        scheduledDate: DateTime.now().add(const Duration(days: 2)),
        timeSlot: '9:00 AM - 11:00 AM',
        status: BookingStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ];
    // Merge in any newly created bookings for this agent
    final newForAgent = _bookings.where((b) => b.agentId == agentId).toList();
    return Right([...newForAgent, ...sampleAgentBookings]);
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getBookingsForProperty(String propertyId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Filter in-memory bookings by propertyId
    final forProperty = _bookings.where((b) => b.propertyId == propertyId).toList();
    return Right(forProperty);
  }

  @override
  Future<Either<Failure, BookingEntity>> getBookingById(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final booking = _bookings.where((b) => b.id == id).firstOrNull;
    if (booking == null) {
      return const Left(NotFoundFailure(message: 'Booking not found'));
    }
    return Right(booking);
  }

  @override
  Future<Either<Failure, void>> cancelBooking(String id, {String? reason}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> updateBookingStatus(String id, BookingStatus status) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return const Right(null);
  }
}

extension _ListFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
