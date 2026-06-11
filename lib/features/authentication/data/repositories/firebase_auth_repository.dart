import 'dart:io';
import '../../../../core/services/image_upload_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/services/image_upload_service.dart';
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  final ImageUploadService _uploadService;

  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
    ImageUploadService? uploadService,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _uploadService = uploadService ?? ImageUploadService();

  // ─── Auth State Stream ────────────────────────────────────────────────────

  @override
  Stream<UserEntity?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _fetchUserEntity(firebaseUser.uid);
    });
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _fetchUserEntity(credential.user!.uid);
      return Right(user);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(message: _mapFirebaseError(e)));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Register ─────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required UserRole role,
    File? idFront,
    File? idBack,
    File? selfie,
    Map<String, dynamic>? location,
  }) async {
    try {
      print('Repo: Creating user with email: $email');
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('Repo: User created in Auth: ${credential.user?.uid}');
      await credential.user!.updateDisplayName(name);

      final now = DateTime.now();
      const isApproved = true; 

      // Upload images if agent
      String? idFrontUrl;
      String? idBackUrl;
      String? selfieUrl;

      if (role == UserRole.agent) {
        if (idFront != null) {
          final res = await _uploadService.uploadImage(file: idFront, path: 'verification/${credential.user!.uid}_front.jpg');
          idFrontUrl = res.getOrElse(() => '');
        }
        if (idBack != null) {
          final res = await _uploadService.uploadImage(file: idBack, path: 'verification/${credential.user!.uid}_back.jpg');
          idBackUrl = res.getOrElse(() => '');
        }
        if (selfie != null) {
          final res = await _uploadService.uploadImage(file: selfie, path: 'verification/${credential.user!.uid}_selfie.jpg');
          selfieUrl = res.getOrElse(() => '');
        }
      }

      final userEntity = UserEntity(
        id: credential.user!.uid,
        email: email.trim(),
        name: name,
        phone: phone,
        role: role,
        idFrontUrl: idFrontUrl,
        idBackUrl: idBackUrl,
        selfieUrl: selfieUrl,
        isApproved: isApproved,
        location: location,
        createdAt: now,
        updatedAt: now,
      );

      // Save user profile to Firestore
      print('Repo: Saving user to Firestore...');
      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(_userToFirestore(userEntity));
      print('Repo: User saved to Firestore successfully.');

      return Right(userEntity);
    } on FirebaseAuthException catch (e) {
      print('Repo: Firebase Auth Error: ${e.code} - ${e.message}');
      return Left(AuthFailure(message: _mapFirebaseError(e)));
    } catch (e) {
      print('Repo: General Error: $e');
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Google Sign-In ───────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Left(AuthFailure(message: 'Google sign-in was cancelled.'));
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        return const Left(AuthFailure(message: 'Google sign-in failed.'));
      }

      // Check if user doc exists; create if new
      final docRef = _firestore.collection('users').doc(firebaseUser.uid);
      final doc = await docRef.get();
      if (!doc.exists) {
        final now = DateTime.now();
        final newUser = UserEntity(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? googleUser.email,
          name: firebaseUser.displayName ?? googleUser.displayName ?? 'User',
          role: UserRole.customer,
          avatar: firebaseUser.photoURL,
          createdAt: now,
          updatedAt: now,
        );
        await docRef.set(_userToFirestore(newUser));
        return Right(newUser);
      }
      final user = await _fetchUserEntity(firebaseUser.uid);
      return Right(user);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(message: _mapFirebaseError(e)));
    } catch (e) {
      return Left(ServerFailure(message: 'Google sign-in failed: ${e.toString()}'));
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Get Current User ─────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) return const Right(null);
      final user = await _fetchUserEntity(firebaseUser.uid);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Password Reset ───────────────────────────────────────────────────────

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(message: _mapFirebaseError(e)));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Update Profile ───────────────────────────────────────────────────────

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  }) async {
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        return const Left(AuthFailure(message: 'Not authenticated'));
      }

      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (avatar != null) updates['avatar'] = avatar;

      await _firestore.collection('users').doc(firebaseUser.uid).update(updates);
      if (name != null) await firebaseUser.updateDisplayName(name);

      final updated = await _fetchUserEntity(firebaseUser.uid);
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  Future<UserEntity> _fetchUserEntity(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return _userFromFirestore(uid, doc.data()!);
      }
    } catch (e) {
      print('Repo: Error fetching user doc: $e');
      // Continue to fallback
    }
    // Fallback: create from Firebase Auth data
    final firebaseUser = _auth.currentUser;
    final now = DateTime.now();
    return UserEntity(
      id: uid,
      email: firebaseUser?.email ?? '',
      name: firebaseUser?.displayName ?? 'User',
      avatar: firebaseUser?.photoURL,
      role: UserRole.customer,
      createdAt: now,
      updatedAt: now,
    );
  }

  UserEntity _userFromFirestore(String uid, Map<String, dynamic> data) {
    return UserEntity(
      id: uid,
      email: data['email'] as String? ?? '',
      name: data['name'] as String? ?? 'User',
      phone: data['phone'] as String?,
      role: _roleFromString(data['role'] as String?),
      avatar: data['avatar'] as String?,
      idFrontUrl: data['idFrontUrl'] as String?,
      idBackUrl: data['idBackUrl'] as String?,
      selfieUrl: data['selfieUrl'] as String?,
      fcmToken: data['fcmToken'] as String?,
      isApproved: data['isApproved'] as bool? ?? true,
      location: data['location'] as Map<String, dynamic>?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> _userToFirestore(UserEntity user) {
    return {
      'email': user.email,
      'name': user.name,
      'phone': user.phone,
      'role': user.role.name,
      'avatar': user.avatar,
      'idFrontUrl': user.idFrontUrl,
      'idBackUrl': user.idBackUrl,
      'selfieUrl': user.selfieUrl,
      'fcmToken': user.fcmToken,
      'isApproved': user.isApproved,
      'location': user.location,
      'createdAt': user.createdAt != null ? Timestamp.fromDate(user.createdAt) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserRole _roleFromString(String? role) {
    switch (role) {
      case 'agent':
        return UserRole.agent;
      case 'admin':
        return UserRole.admin;
      case 'customer':
        return UserRole.customer;
      default:
        return UserRole.customer;
    }
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
