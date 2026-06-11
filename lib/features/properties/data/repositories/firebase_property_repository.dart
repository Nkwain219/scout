import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/property.dart';
import '../../domain/repositories/property_repository.dart';
import 'property_repository_impl.dart'; // Import Mock Repo

class FirebasePropertyRepository implements PropertyRepository {
  final FirebaseFirestore _firestore;

  FirebasePropertyRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  @override
  Future<Either<Failure, List<PropertyEntity>>> getProperties({
    PropertyFilter? filter,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      Query query = _firestore.collection('properties').orderBy('createdAt', descending: true);

      // Basic server-side filtering (limited by Firestore index requirements)
      if (filter != null) {
        if (filter.minPrice != null) query = query.where('price', isGreaterThanOrEqualTo: filter.minPrice);
        if (filter.listingType != null) query = query.where('listingType', isEqualTo: filter.listingType!.name);
        // Note: Complex filtering with multiple ranges requires composite indexes.
        // For now, we fetch more and filter client-side if needed for complex queries.
      }

      final snapshot = await query.get();
      var properties = snapshot.docs
          .map((doc) => PropertyEntity.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // Combine with Mock Properties
      properties.addAll(MockPropertyRepository.mockProperties);

      // Client-side filtering for properties that Firestore can't easily handle without indexes
      // Client-side filtering ensures Mock properties are also filtered correctly
      if (filter != null) {
        if (filter.minPrice != null) {
          properties = properties.where((p) => p.price >= filter.minPrice!).toList();
        }
        if (filter.listingType != null) {
          properties = properties.where((p) => p.listingType == filter.listingType).toList();
        }
        if (filter.maxPrice != null) {
          properties = properties.where((p) => p.price <= filter.maxPrice!).toList();
        }
        if (filter.minBedrooms != null) {
          properties = properties.where((p) => p.bedrooms >= filter.minBedrooms!).toList();
        }
        if (filter.minBathrooms != null) {
          properties = properties.where((p) => p.bathrooms >= filter.minBathrooms!).toList();
        }
        if (filter.city != null && filter.city!.isNotEmpty) {
          properties = properties.where((p) => p.address.city.toLowerCase() == filter.city!.toLowerCase()).toList();
        }
        if (filter.types != null && filter.types!.isNotEmpty) {
          properties = properties.where((p) => filter.types!.contains(p.propertyType)).toList();
        }
      }

      return Right(properties);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getFeaturedProperties() async {
    try {
      final snapshot = await _firestore
          .collection('properties')
          .where('featured', isEqualTo: true)
          .limit(10)
          .get();
      
      final properties = snapshot.docs
          .map((doc) => PropertyEntity.fromMap(doc.data(), doc.id))
          .toList();
      
      // Add Mock Featured
      properties.addAll(MockPropertyRepository.mockProperties.where((p) => p.featured));

      return Right(properties);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PropertyEntity>> getPropertyById(String id) async {
    return getProperty(id);
  }

  // Alias for getPropertyById to satisfy interface if needed, or helper
  Future<Either<Failure, PropertyEntity>> getProperty(String id) async {
    try {
      final doc = await _firestore.collection('properties').doc(id).get();
      if (doc.exists) {
        return Right(PropertyEntity.fromMap(doc.data()!, doc.id));
      } else {
        // Try to find in mock properties
        try {
          final mockProp = MockPropertyRepository.mockProperties.firstWhere((p) => p.id == id);
          return Right(mockProp);
        } catch (_) {
          return Left(const ServerFailure(message: 'Property not found'));
        }
      }
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getPropertiesByAgent(String agentId) async {
    try {
      final snapshot = await _firestore
          .collection('properties')
          .where('agentId', isEqualTo: agentId)
          .orderBy('createdAt', descending: true)
          .get();
      
      final properties = snapshot.docs
          .map((doc) => PropertyEntity.fromMap(doc.data(), doc.id))
          .toList();

      // Add Mock Agent properties
      properties.addAll(MockPropertyRepository.mockProperties.where((p) => p.agentId == agentId));

      return Right(properties);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getSimilarProperties(
    String propertyId,
    PropertyType type,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('properties')
          .where('propertyType', isEqualTo: type.name)
          .limit(5)
          .get();

      final properties = snapshot.docs
          .map((doc) => PropertyEntity.fromMap(doc.data(), doc.id))
          .where((p) => p.id != propertyId)
          .toList();
      
      // Add Mock Similar
      properties.addAll(MockPropertyRepository.mockProperties.where((p) => p.propertyType == type && p.id != propertyId));
      
      return Right(properties);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> addProperty(PropertyEntity property) async {
    try {
      await _firestore.collection('properties').doc(property.id).set(property.toMap());
      return Right(property.id);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProperty(PropertyEntity property) async {
    try {
      await _firestore.collection('properties').doc(property.id).update(property.toMap());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProperty(String id) async {
    try {
      await _firestore.collection('properties').doc(id).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> incrementViews(String id) async {
    try {
      await _firestore.collection('properties').doc(id).update({
        'views': FieldValue.increment(1),
      });
      return const Right(null);
    } catch (e) {
      // Fail silently for view increments
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> searchProperties(String query) async {
    try {
      final snapshot = await _firestore
          .collection('properties')
          .orderBy('createdAt', descending: true)
          .get();

      final allProperties = snapshot.docs
          .map((doc) => PropertyEntity.fromMap(doc.data(), doc.id))
          .toList();
      
      final lowerQuery = query.toLowerCase();
      final filtered = allProperties.where((p) {
        return p.title.toLowerCase().contains(lowerQuery) ||
               p.address.city.toLowerCase().contains(lowerQuery) ||
               p.address.street.toLowerCase().contains(lowerQuery);
      }).toList();

      // Add Mock Search matches
      final mockMatches = MockPropertyRepository.mockProperties.where((p) {
        return p.title.toLowerCase().contains(lowerQuery) ||
               p.address.city.toLowerCase().contains(lowerQuery) ||
               p.address.street.toLowerCase().contains(lowerQuery);
      });
      filtered.addAll(mockMatches);

      return Right(filtered);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
