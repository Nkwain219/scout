import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import '../../features/authentication/data/repositories/firebase_auth_repository.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/properties/data/repositories/firebase_property_repository.dart';
import '../../features/properties/data/repositories/property_repository_impl.dart';
import '../../features/properties/domain/repositories/property_repository.dart';
import '../../features/bookings/data/repositories/firebase_booking_repository.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/favorites/data/services/favorites_service.dart';
import '../services/notification_service.dart';
import '../services/image_upload_service.dart';


final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Firebase instances
  final firebaseAuth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  // Configure Firestore settings for better offline support
  firestore.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => FirebaseAuthRepository(
      auth: firebaseAuth,
      firestore: firestore,
      uploadService: sl(),
    ),
  );

  sl.registerLazySingleton<PropertyRepository>(
    () => FirebasePropertyRepository(firestore: firestore),
  );
  // sl.registerLazySingleton<PropertyRepository>(
  //   () => MockPropertyRepository(),
  // );

  sl.registerLazySingleton<BookingRepository>(
    () => FirebaseBookingRepository(
      firestore: firestore,
      auth: firebaseAuth,
    ),
  );

  // Favorites service
  sl.registerLazySingleton<FavoritesService>(
    () => FavoritesService(firestore: firestore, auth: firebaseAuth),
  );

  // Notification Service
  sl.registerLazySingleton<NotificationService>(() => NotificationService());

  // Image Upload Service
  sl.registerLazySingleton<ImageUploadService>(() => ImageUploadService());

  // BLoCs
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      authRepository: sl(),
      notificationService: sl(),
    ),
  );
}
