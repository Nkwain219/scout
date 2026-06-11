import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Mock implementation of AuthRepository for development/demo purposes.
/// Replace with real Firebase implementation when firebase is configured.
class MockAuthRepository implements AuthRepository {
  UserEntity? _currentUser;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (email.isEmpty || password.isEmpty) {
      return const Left(AuthFailure(message: 'Email and password are required.'));
    }
    if (password.length < 6) {
      return const Left(AuthFailure(message: 'Invalid email or password.'));
    }
    final user = UserEntity(
      id: 'user_001',
      email: email,
      name: email.split('@').first,
      role: email.contains('agent') ? UserRole.agent : UserRole.customer,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _currentUser = user;
    return Right(user);
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final user = UserEntity(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      phone: phone,
      role: role,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _currentUser = user;
    return Right(user);
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final user = UserEntity(
      id: 'google_user_001',
      email: 'user@gmail.com',
      name: 'Google User',
      role: UserRole.customer,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _currentUser = user;
    return Right(user);
  }

  @override
  Future<Either<Failure, void>> logout() async {
    _currentUser = null;
    return const Right(null);
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Right(_currentUser);
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const Right(null);
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (_currentUser == null) {
      return const Left(AuthFailure(message: 'Not authenticated'));
    }
    final updated = _currentUser!.copyWith(
      name: name,
      phone: phone,
      avatar: avatar,
      updatedAt: DateTime.now(),
    );
    _currentUser = updated;
    return Right(updated);
  }

  @override
  Stream<UserEntity?> get authStateChanges => Stream.value(_currentUser);
}
