import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Exposes the singleton [AuthRepository] registered in GetIt to the
/// Riverpod widget tree.
final authRepositoryProvider = Provider<AuthRepository>((ref) => sl<AuthRepository>());

/// Live stream of the current auth state — GoRouter's redirect logic and
/// the splash screen both listen to this to decide where to send the user.
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Drives the login/register/forgot-password screens: holds loading state
/// and surfaces a single error message for the UI to display.
class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._repository) : super(const AsyncValue.data(null));

  final AuthRepository _repository;

  Future<bool> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    final result = await _repository.signInWithEmail(email: email, password: password);
    return result.when(
      success: (_) {
        state = const AsyncValue.data(null);
        return true;
      },
      failure: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<bool> register(String email, String password, String displayName) async {
    state = const AsyncValue.loading();
    final result = await _repository.registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    return result.when(
      success: (_) {
        state = const AsyncValue.data(null);
        return true;
      },
      failure: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await _repository.signInWithGoogle();
    return result.when(
      success: (_) {
        state = const AsyncValue.data(null);
        return true;
      },
      failure: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<bool> signInWithApple() async {
    state = const AsyncValue.loading();
    final result = await _repository.signInWithApple();
    return result.when(
      success: (_) {
        state = const AsyncValue.data(null);
        return true;
      },
      failure: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<bool> continueAsGuest() async {
    state = const AsyncValue.loading();
    final result = await _repository.continueAsGuest();
    return result.when(
      success: (_) {
        state = const AsyncValue.data(null);
        return true;
      },
      failure: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<bool> sendPasswordReset(String email) async {
    state = const AsyncValue.loading();
    final result = await _repository.sendPasswordResetEmail(email);
    return result.when(
      success: (_) {
        state = const AsyncValue.data(null);
        return true;
      },
      failure: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return false;
      },
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});
