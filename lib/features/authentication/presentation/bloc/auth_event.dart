import 'package:equatable/equatable.dart';
import 'dart:io';
import '../../domain/entities/user.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatusEvent extends AuthEvent {
  const AuthCheckStatusEvent();
}

class AuthGuestLoginEvent extends AuthEvent {
  const AuthGuestLoginEvent();
}

class AuthLoginEvent extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterEvent extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final String phone;
  final UserRole role;
  final File? idFront;
  final File? idBack;
  final File? selfie;
  final Map<String, dynamic>? location;

  const AuthRegisterEvent({
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
    required this.role,
    this.idFront,
    this.idBack,
    this.selfie,
    this.location,
  });

  @override
  List<Object?> get props => [
        email,
        name,
        phone,
        role,
        idFront,
        idBack,
        selfie,
        location,
      ];
}

class AuthGoogleSignInEvent extends AuthEvent {
  const AuthGoogleSignInEvent();
}

class AuthLogoutEvent extends AuthEvent {
  const AuthLogoutEvent();
}

class AuthUpdateProfileEvent extends AuthEvent {
  final String? name;
  final String? phone;
  final String? avatar;

  const AuthUpdateProfileEvent({this.name, this.phone, this.avatar});

  @override
  List<Object?> get props => [name, phone, avatar];
}
