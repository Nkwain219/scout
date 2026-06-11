import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/property.dart';

class PropertyFilter {
  final double? minPrice;
  final double? maxPrice;
  final List<PropertyType>? types;
  final ListingType? listingType;
  final int? minBedrooms;
  final int? minBathrooms;
  final double? minSqft;
  final double? maxSqft;
  final List<String>? amenities;
  final String? city;
  final String? state;

  const PropertyFilter({
    this.minPrice,
    this.maxPrice,
    this.types,
    this.listingType,
    this.minBedrooms,
    this.minBathrooms,
    this.minSqft,
    this.maxSqft,
    this.amenities,
    this.city,
    this.state,
  });

  bool get hasFilters =>
      minPrice != null ||
      maxPrice != null ||
      (types != null && types!.isNotEmpty) ||
      listingType != null ||
      minBedrooms != null ||
      minBathrooms != null ||
      minSqft != null ||
      maxSqft != null ||
      (amenities != null && amenities!.isNotEmpty) ||
      city != null ||
      state != null;

  int get activeFilterCount {
    int count = 0;
    if (minPrice != null || maxPrice != null) count++;
    if (types != null && types!.isNotEmpty) count++;
    if (listingType != null) count++;
    if (minBedrooms != null) count++;
    if (minBathrooms != null) count++;
    if (minSqft != null || maxSqft != null) count++;
    if (amenities != null && amenities!.isNotEmpty) count++;
    return count;
  }
}

abstract class PropertyRepository {
  Future<Either<Failure, List<PropertyEntity>>> getProperties({
    PropertyFilter? filter,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, List<PropertyEntity>>> getFeaturedProperties();

  Future<Either<Failure, PropertyEntity>> getPropertyById(String id);

  Future<Either<Failure, List<PropertyEntity>>> searchProperties(String query);

  Future<Either<Failure, List<PropertyEntity>>> getPropertiesByAgent(String agentId);

  Future<Either<Failure, String>> addProperty(PropertyEntity property);

  Future<Either<Failure, void>> updateProperty(PropertyEntity property);

  Future<Either<Failure, void>> deleteProperty(String id);

  Future<Either<Failure, void>> incrementViews(String id);

  Future<Either<Failure, List<PropertyEntity>>> getSimilarProperties(
    String propertyId,
    PropertyType type,
  );
}
