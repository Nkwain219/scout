import 'package:equatable/equatable.dart';

enum UserRole { guest, customer, agent, admin }

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final UserRole role;
  final String? avatar;
  final String? idFrontUrl;
  final String? idBackUrl;
  final String? selfieUrl;
  final String? fcmToken;
  final bool? isApproved;
  final Map<String, dynamic>? location; // {lat: double, lng: double, address: String}
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    required this.role,
    this.avatar,
    this.idFrontUrl,
    this.idBackUrl,
    this.selfieUrl,
    this.fcmToken,
    this.isApproved,
    this.location,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isGuest => role == UserRole.guest;
  bool get isCustomer => role == UserRole.customer;
  bool get isAgent => role == UserRole.agent;
  bool get isAdmin => role == UserRole.admin;

  UserEntity copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    UserRole? role,
    String? avatar,
    String? idFrontUrl,
    String? idBackUrl,
    String? selfieUrl,
    String? fcmToken,
    bool? isApproved,
    Map<String, dynamic>? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      idFrontUrl: idFrontUrl ?? this.idFrontUrl,
      idBackUrl: idBackUrl ?? this.idBackUrl,
      selfieUrl: selfieUrl ?? this.selfieUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      isApproved: isApproved ?? this.isApproved,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        phone,
        role,
        avatar,
        idFrontUrl,
        idBackUrl,
        selfieUrl,
        fcmToken,
        isApproved,
        location,
      ];
}
