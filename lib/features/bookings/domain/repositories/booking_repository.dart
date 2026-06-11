import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';

abstract class BookingRepository {
  Future<Either<Failure, BookingEntity>> createBooking({
    required String propertyId,
    required String propertyTitle,
    required String? propertyImage,
    required String agentId,
    required String agentName,
    required DateTime scheduledDate,
    required String timeSlot,
    String? notes,
  });

  Future<Either<Failure, List<BookingEntity>>> getUserBookings(String userId);

  Future<Either<Failure, List<BookingEntity>>> getAgentBookings(String agentId);

  Future<Either<Failure, List<BookingEntity>>> getBookingsForProperty(String propertyId);

  Future<Either<Failure, BookingEntity>> getBookingById(String id);

  Future<Either<Failure, void>> cancelBooking(String id, {String? reason});

  Future<Either<Failure, void>> updateBookingStatus(String id, BookingStatus status);
}
