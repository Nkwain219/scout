import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../../core/services/notification_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final NotificationService _notificationService;
  StreamSubscription<UserEntity?>? _authSubscription;

  AuthBloc({
    required AuthRepository authRepository,
    required NotificationService notificationService,
  })  : _authRepository = authRepository,
        _notificationService = notificationService,
        super(const AuthInitialState()) {
    on<AuthCheckStatusEvent>(_onCheckStatus);
    on<AuthLoginEvent>(_onLogin);
    on<AuthRegisterEvent>(_onRegister);
    on<AuthGoogleSignInEvent>(_onGoogleSignIn);
    on<AuthLogoutEvent>(_onLogout);
    on<AuthUpdateProfileEvent>(_onUpdateProfile);
    on<AuthGuestLoginEvent>(_onGuestLogin);
    on<_AuthUserChangedEvent>(_onUserChanged);

    // Subscribe to Firebase auth state stream
    _authSubscription = _authRepository.authStateChanges.listen(
      (user) => add(_AuthUserChangedEvent(user: user)),
    );
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }

  // ─── Internal: Auth State Stream Changed ─────────────────────────────────

  Future<void> _onUserChanged(
    _AuthUserChangedEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoadingState) return; // Don't override loading states
    if (event.user != null) {
      // Initialize/update FCM token when user is authenticated
      _notificationService.setupToken();
      emit(AuthAuthenticatedState(user: event.user!));
    } else {
      // Only emit unauthenticated if we're not in initial state (avoid flicker)
      if (state is! AuthInitialState) {
        emit(const AuthUnauthenticatedState());
      }
    }
  }

  // ─── Check Status ─────────────────────────────────────────────────────────

  Future<void> _onCheckStatus(
    AuthCheckStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    final result = await _authRepository.getCurrentUser();
    result.fold(
      (failure) => emit(const AuthUnauthenticatedState()),
      (user) {
        if (user != null) {
          emit(AuthAuthenticatedState(user: user));
        } else {
          emit(const AuthUnauthenticatedState());
        }
      },
    );
  }

  // ─── Login ────────────────────────────────────────────────────────────────
  Future<void> _onLogin(
    AuthLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    // emit(const AuthLoadingState()); // Removed to prevent AppShell from showing Splash
    final result = await _authRepository.login(
      email: event.email,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthAuthenticatedState(user: user)),
    );
  }

  // ─── Register ─────────────────────────────────────────────────────────────

  Future<void> _onRegister(
    AuthRegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    print('AuthBloc: Registering user ${event.email}');
    // emit(const AuthLoadingState()); // Removed to prevent AppShell from showing Splash
    final result = await _authRepository.register(
      email: event.email,
      password: event.password,
      name: event.name,
      phone: event.phone,
      role: event.role,
      idFront: event.idFront,
      idBack: event.idBack,
      selfie: event.selfie,
      location: event.location,
    );
    result.fold(
      (failure) {
        print('AuthBloc: Registration failed: ${failure.message}');
        emit(AuthErrorState(message: failure.message));
      },
      (user) {
        print('AuthBloc: Registration successful for ${user.id}');
        emit(AuthAuthenticatedState(user: user));
      },
    );
  }

  // ─── Google Sign-In ───────────────────────────────────────────────────────

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInEvent event,
    Emitter<AuthState> emit,
  ) async {
    // emit(const AuthLoadingState()); // Removed to prevent AppShell from showing Splash
    final result = await _authRepository.signInWithGoogle();
    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthAuthenticatedState(user: user)),
    );
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  Future<void> _onLogout(
    AuthLogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    await _authRepository.logout();
    emit(const AuthUnauthenticatedState());
  }

  // ─── Update Profile ───────────────────────────────────────────────────────

  Future<void> _onUpdateProfile(
    AuthUpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AuthAuthenticatedState) return;

    final result = await _authRepository.updateProfile(
      name: event.name,
      phone: event.phone,
      avatar: event.avatar,
    );
    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthAuthenticatedState(user: user)),
    );
  }
  // ─── Guest Login ──────────────────────────────────────────────────────────

  Future<void> _onGuestLogin(
    AuthGuestLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthGuestState());
  }
}

/// Internal event for Firebase auth state stream changes
class _AuthUserChangedEvent extends AuthEvent {
  final UserEntity? user;
  const _AuthUserChangedEvent({this.user});

  @override
  List<Object?> get props => [user];
}
