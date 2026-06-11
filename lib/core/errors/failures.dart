import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server error. Please try again later.'});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection. Please check your network.'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error. Could not load local data.'});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'The requested resource was not found.'});
}

class PermissionFailure extends Failure {
  const PermissionFailure({super.message = 'Permission denied.'});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

class StorageFailure extends Failure {
  const StorageFailure({required super.message});
}
