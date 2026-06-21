import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/signup_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/check_auth_status_usecase.dart';
import '../../data/datasources/remote_auth_datasource.dart';
import '../../data/datasources/local_auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import 'user_provider.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
  loading,
  error,
  signedUp,
}

class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;

  AuthState({required this.status, this.user, this.errorMessage});

  factory AuthState.initial() => AuthState(status: AuthStatus.initial);
  factory AuthState.loading() => AuthState(status: AuthStatus.loading);
  factory AuthState.authenticated(UserEntity user) =>
      AuthState(status: AuthStatus.authenticated, user: user);
  factory AuthState.unauthenticated() =>
      AuthState(status: AuthStatus.unauthenticated);
  factory AuthState.error(String message) =>
      AuthState(status: AuthStatus.error, errorMessage: message);
  factory AuthState.signedUp() => AuthState(status: AuthStatus.signedUp);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckAuthStatusUseCase checkAuthStatusUseCase;

  AuthNotifier({
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.logoutUseCase,
    required this.checkAuthStatusUseCase,
  }) : super(AuthState.initial());

  Future<void> login(String email, String password) async {
    state = AuthState.loading();
    try {
      final result = await loginUseCase(email, password);
      result.fold(
        (failure) => state = AuthState.error(_friendlyMessage(failure.message)),
        (user) => state = AuthState.authenticated(user),
      );
    } catch (e) {
      debugPrint('[AuthNotifier] Login error: $e');
      state = AuthState.error(_friendlyMessage(e.toString()));
    }
  }

  String _friendlyMessage(String raw) {
    if (raw.contains('email-already-in-use')) {
      return 'An account already exists with this email.';
    } else if (raw.contains('user-not-found')) {
      return 'No account found for this email.';
    } else if (raw.contains('wrong-password')) {
      return 'Incorrect password. Please try again.';
    } else if (raw.contains('invalid-email')) {
      return 'The email address is not valid.';
    } else if (raw.contains('weak-password')) {
      return 'Password should be at least 6 characters.';
    } else if (raw.contains('network-request-failed')) {
      return 'Network error. Check your connection.';
    } else if (raw.contains('Google Sign-In cancelled')) {
      return 'Google sign-in was cancelled.';
    }
    return raw;
  }

  Future<void> signUp(
    String email,
    String password,
    String username,
    String? imagePath,
  ) async {
    state = AuthState.loading();
    try {
      final result = await signUpUseCase(email, password);
      result.fold(
        (failure) => state = AuthState.error(_friendlyMessage(failure.message)),
        (user) {
          // Profile data is handled by UserNotifier, which was called from the UI.
          // Registration successful, redirect to login.
          state = AuthState.signedUp();
        },
      );
    } catch (e) {
      debugPrint('[AuthNotifier] SignUp error: $e');
      state = AuthState.error(_friendlyMessage(e.toString()));
    }
  }

  Future<void> logout() async {
    state = AuthState.loading();
    final result = await logoutUseCase();
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (_) => state = AuthState.unauthenticated(),
    );
  }

  Future<void> checkAuthStatus() async {
    // Wrap state update in microtask to avoid "modify while building" error
    Future.microtask(() => state = AuthState.loading());
    try {
      final result = await checkAuthStatusUseCase();
      if (!mounted) return;
      result.fold((failure) => state = AuthState.unauthenticated(), (user) {
        if (user != null) {
          state = AuthState.authenticated(user);
        } else {
          state = AuthState.unauthenticated();
        }
      });
    } catch (e) {
      debugPrint('[AuthNotifier] Error checking auth status: $e');
      if (mounted) state = AuthState.unauthenticated();
    }
  }
}

// Dependency Injection with Riverpod

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final remoteAuthDataSourceProvider = Provider<RemoteAuthDataSource>((ref) {
  return RemoteAuthDataSourceImpl(firebaseAuth: ref.read(firebaseAuthProvider));
});

final localAuthDataSourceProvider = Provider<LocalAuthDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalAuthDataSourceImpl(sharedPreferences: prefs);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.read(remoteAuthDataSourceProvider),
    localDataSource: ref.read(localAuthDataSourceProvider),
  );
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  final repository = ref.read(authRepositoryProvider);
  return AuthNotifier(
    loginUseCase: LoginUseCase(repository),
    signUpUseCase: SignUpUseCase(repository),
    logoutUseCase: LogoutUseCase(repository),
    checkAuthStatusUseCase: CheckAuthStatusUseCase(repository),
  );
});
