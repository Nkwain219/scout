import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum PropertyType { house, apartment, condo, villa, commercial, land }

enum ListingType { sale, rent }

enum PropertyStatus { active, sold, rented, draft, pending }

class PropertyAddress extends Equatable {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  const PropertyAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  String get fullAddress => '$street, $city, $state $zipCode';
  String get shortAddress => '$city, $state';

  PropertyAddress copyWith({
    String? street,
    String? city,
    String? state,
    String? zipCode,
    String? country,
  }) {
    return PropertyAddress(
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
    );
  }

  @override
  List<Object?> get props => [street, city, state, zipCode, country];
}

class PropertyAvailability extends Equatable {
  final List<String> days;
  final List<String> timeSlots;
  final List<DateTime> blockedDates;

  const PropertyAvailability({
    required this.days,
    required this.timeSlots,
    required this.blockedDates,
  });

  @override
  List<Object?> get props => [days, timeSlots, blockedDates];
}

class PropertyEntity extends Equatable {
  final String id;
  final String agentId;
  final String agentName;
  final String? agentAvatar;
  final double? agentRating;
  final String title;
  final String description;
  final double price;
  final PropertyType propertyType;
  final ListingType listingType;
  final int bedrooms;
  final int bathrooms;
  final double sqft;
  final int? yearBuilt;
  final int? parkingSpaces;
  final PropertyAddress address;
  final double latitude;
  final double longitude;
  final List<String> images;
  final String primaryImage;
  final List<String> amenities;
  final PropertyStatus status;
  final int views;
  final bool featured;
  final PropertyAvailability? availability;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PropertyEntity({
    required this.id,
    required this.agentId,
    required this.agentName,
    this.agentAvatar,
    this.agentRating,
    required this.title,
    required this.description,
    required this.price,
    required this.propertyType,
    required this.listingType,
    required this.bedrooms,
    required this.bathrooms,
    required this.sqft,
    this.yearBuilt,
    this.parkingSpaces,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.images,
    required this.primaryImage,
    required this.amenities,
    required this.status,
    required this.views,
    required this.featured,
    this.availability,
    required this.createdAt,
    required this.updatedAt,
  });

  String get propertyTypeLabel {
    switch (propertyType) {
      case PropertyType.house:
        return 'House';
      case PropertyType.apartment:
        return 'Apartment';
      case PropertyType.condo:
        return 'Condo';
      case PropertyType.villa:
        return 'Villa';
      case PropertyType.commercial:
        return 'Commercial';
      case PropertyType.land:
        return 'Land';
    }
  }

  bool get isForSale => listingType == ListingType.sale;
  bool get isForRent => listingType == ListingType.rent;

  PropertyEntity copyWith({
    String? id,
    String? agentId,
    String? agentName,
    String? agentAvatar,
    double? agentRating,
    String? title,
    String? description,
    double? price,
    PropertyType? propertyType,
    ListingType? listingType,
    int? bedrooms,
    int? bathrooms,
    double? sqft,
    int? yearBuilt,
    int? parkingSpaces,
    PropertyAddress? address,
    double? latitude,
    double? longitude,
    List<String>? images,
    String? primaryImage,
    List<String>? amenities,
    PropertyStatus? status,
    int? views,
    bool? featured,
    PropertyAvailability? availability,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PropertyEntity(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
      agentAvatar: agentAvatar ?? this.agentAvatar,
      agentRating: agentRating ?? this.agentRating,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      propertyType: propertyType ?? this.propertyType,
      listingType: listingType ?? this.listingType,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      sqft: sqft ?? this.sqft,
      yearBuilt: yearBuilt ?? this.yearBuilt,
      parkingSpaces: parkingSpaces ?? this.parkingSpaces,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      images: images ?? this.images,
      primaryImage: primaryImage ?? this.primaryImage,
      amenities: amenities ?? this.amenities,
      status: status ?? this.status,
      views: views ?? this.views,
      featured: featured ?? this.featured,
      availability: availability ?? this.availability,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, agentId, title, price, propertyType, listingType, status];

  factory PropertyEntity.fromMap(Map<String, dynamic> map, String id) {
    return PropertyEntity(
      id: id,
      agentId: map['agentId'] ?? '',
      agentName: map['agentName'] ?? 'Unknown Agent',
      agentAvatar: map['agentAvatar'],
      agentRating: (map['agentRating'] as num?)?.toDouble() ?? 0.0,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      propertyType: PropertyType.values.firstWhere(
        (e) => e.name == map['propertyType'],
        orElse: () => PropertyType.house,
      ),
      listingType: ListingType.values.firstWhere(
        (e) => e.name == map['listingType'],
        orElse: () => ListingType.rent,
      ),
      bedrooms: map['bedrooms'] ?? 0,
      bathrooms: map['bathrooms'] ?? 0,
      sqft: (map['sqft'] as num?)?.toDouble() ?? 0.0,
      yearBuilt: map['yearBuilt'],
      parkingSpaces: map['parkingSpaces'],
      address: PropertyAddress(
        street: map['address']['street'] ?? '',
        city: map['address']['city'] ?? '',
        state: map['address']['state'] ?? '',
        zipCode: map['address']['zipCode'] ?? '',
        country: map['address']['country'] ?? '',
      ),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      images: List<String>.from(map['images'] ?? []),
      primaryImage: map['primaryImage'] ?? '',
      amenities: List<String>.from(map['amenities'] ?? []),
      status: PropertyStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PropertyStatus.active,
      ),
      views: map['views'] ?? 0,
      featured: map['featured'] ?? false,
      availability: map['availability'] != null
          ? PropertyAvailability(
              days: List<String>.from(map['availability']['days'] ?? []),
              timeSlots: List<String>.from(map['availability']['timeSlots'] ?? []),
              blockedDates: (map['availability']['blockedDates'] as List?)
                      ?.map((e) => (e as Timestamp).toDate())
                      .toList() ??
                  [],
            )
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'agentId': agentId,
      'agentName': agentName,
      'agentAvatar': agentAvatar,
      'agentRating': agentRating,
      'title': title,
      'description': description,
      'price': price,
      'propertyType': propertyType.name,
      'listingType': listingType.name,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'sqft': sqft,
      'yearBuilt': yearBuilt,
      'parkingSpaces': parkingSpaces,
      'address': {
        'street': address.street,
        'city': address.city,
        'state': address.state,
        'zipCode': address.zipCode,
        'country': address.country,
      },
      'latitude': latitude,
      'longitude': longitude,
      'images': images,
      'primaryImage': primaryImage,
      'amenities': amenities,
      'status': status.name,
      'views': views,
      'featured': featured,
      'availability': availability != null
          ? {
              'days': availability!.days,
              'timeSlots': availability!.timeSlots,
              'blockedDates': availability!.blockedDates.map((e) => Timestamp.fromDate(e)).toList(),
            }
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
