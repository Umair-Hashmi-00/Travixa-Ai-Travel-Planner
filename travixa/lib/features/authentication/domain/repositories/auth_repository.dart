import '../../../../core/utils/result.dart';
import '../entities/user_entity.dart';

/// Contract for all authentication operations. The presentation layer
/// depends only on this interface — [AuthRepositoryImpl] is the one place
/// that talks to Firebase, which keeps auth vendor-swappable and testable.
abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;

  UserEntity? get currentUser;

  Future<Result<UserEntity>> signInWithEmail({required String email, required String password});

  Future<Result<UserEntity>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<Result<UserEntity>> signInWithGoogle();

  Future<Result<UserEntity>> signInWithApple();

  Future<Result<UserEntity>> continueAsGuest();

  Future<Result<void>> sendPasswordResetEmail(String email);

  Future<Result<void>> sendEmailVerification();

  Future<Result<void>> updateProfile({String? displayName, String? photoUrl});

  Future<Result<void>> signOut();
}
