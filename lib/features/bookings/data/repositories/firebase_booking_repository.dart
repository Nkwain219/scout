import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

/// Firebase/Firestore implementation of BookingRepository.
class FirebaseBookingRepository implements BookingRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  static const _collection = 'bookings';

  FirebaseBookingRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // ─── Create Booking ───────────────────────────────────────────────────────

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
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return const Left(AuthFailure(message: 'You must be logged in to book a viewing.'));
      }

      // Fetch customer name from Firestore
      String customerName = currentUser.displayName ?? 'User';
      String? customerPhone;
      final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (userDoc.exists) {
        customerName = userDoc.data()?['name'] as String? ?? customerName;
        customerPhone = userDoc.data()?['phone'] as String?;
      }

      final id = const Uuid().v4();
      final now = DateTime.now();
      final booking = BookingEntity(
        id: id,
        customerId: currentUser.uid,
        customerName: customerName,
        customerPhone: customerPhone,
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        propertyImage: propertyImage,
        agentId: agentId,
        agentName: agentName,
        scheduledDate: scheduledDate,
        timeSlot: timeSlot,
        status: BookingStatus.pending,
        notes: notes,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore.collection(_collection).doc(id).set(_bookingToFirestore(booking));
      return Right(booking);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to create booking.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Get User Bookings ────────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<BookingEntity>>> getUserBookings(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: userId)
          .orderBy('scheduledDate', descending: true)
          .get();

      final bookings = snapshot.docs
          .map((doc) => _bookingFromFirestore(doc.id, doc.data()))
          .toList();
      return Right(bookings);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to load bookings.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Get Agent Bookings ───────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<BookingEntity>>> getAgentBookings(String agentId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('agentId', isEqualTo: agentId)
          .orderBy('scheduledDate', descending: true)
          .get();

      final bookings = snapshot.docs
          .map((doc) => _bookingFromFirestore(doc.id, doc.data()))
          .toList();
      return Right(bookings);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to load bookings.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Get Property Bookings ────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<BookingEntity>>> getBookingsForProperty(String propertyId) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return const Left(AuthFailure(message: 'You must be logged in to view bookings.'));
      }

      // We must also filter by agentId == currentUser.uid so that Firestore
      // security rules (which require customerId or agentId == uid per document)
      // are satisfied. Only the property's own agent calls this method.
      final snapshot = await _firestore
          .collection(_collection)
          .where('propertyId', isEqualTo: propertyId)
          .where('agentId', isEqualTo: currentUser.uid)
          .orderBy('scheduledDate', descending: true)
          .get();

      final bookings = snapshot.docs
          .map((doc) => _bookingFromFirestore(doc.id, doc.data()))
          .toList();
      return Right(bookings);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to load bookings.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Get Booking By ID ────────────────────────────────────────────────────

  @override
  Future<Either<Failure, BookingEntity>> getBookingById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (!doc.exists || doc.data() == null) {
        return const Left(NotFoundFailure(message: 'Booking not found.'));
      }
      return Right(_bookingFromFirestore(doc.id, doc.data()!));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to load booking.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Cancel Booking ───────────────────────────────────────────────────────

  @override
  Future<Either<Failure, void>> cancelBooking(String id, {String? reason}) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'status': 'cancelled',
        'cancelReason': reason,
        'cancelledAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to cancel booking.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Update Booking Status ────────────────────────────────────────────────

  @override
  Future<Either<Failure, void>> updateBookingStatus(String id, BookingStatus status) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Failed to update booking.'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  BookingEntity _bookingFromFirestore(String id, Map<String, dynamic> data) {
    return BookingEntity(
      id: id,
      customerId: data['customerId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? 'User',
      customerPhone: data['customerPhone'] as String?,
      propertyId: data['propertyId'] as String? ?? '',
      propertyTitle: data['propertyTitle'] as String? ?? '',
      propertyImage: data['propertyImage'] as String?,
      agentId: data['agentId'] as String? ?? '',
      agentName: data['agentName'] as String? ?? '',
      scheduledDate: (data['scheduledDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSlot: data['timeSlot'] as String? ?? '',
      status: _statusFromString(data['status'] as String?),
      notes: data['notes'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      cancelledAt: (data['cancelledAt'] as Timestamp?)?.toDate(),
      cancelReason: data['cancelReason'] as String?,
    );
  }

  Map<String, dynamic> _bookingToFirestore(BookingEntity booking) {
    return {
      'customerId': booking.customerId,
      'customerName': booking.customerName,
      'customerPhone': booking.customerPhone,
      'propertyId': booking.propertyId,
      'propertyTitle': booking.propertyTitle,
      'propertyImage': booking.propertyImage,
      'agentId': booking.agentId,
      'agentName': booking.agentName,
      'scheduledDate': Timestamp.fromDate(booking.scheduledDate),
      'timeSlot': booking.timeSlot,
      'status': booking.status.name,
      'notes': booking.notes,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  BookingStatus _statusFromString(String? status) {
    switch (status) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'cancelled':
        return BookingStatus.cancelled;
      case 'completed':
        return BookingStatus.completed;
      default:
        return BookingStatus.pending;
    }
  }
}
