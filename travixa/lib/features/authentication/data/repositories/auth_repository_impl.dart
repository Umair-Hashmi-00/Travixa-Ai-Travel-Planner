import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// Firebase-backed implementation of [AuthRepository].
///
/// All Firebase-specific exceptions are caught here and converted into a
/// domain [Failure] with a human-readable message, so screens never need
/// to know about `FirebaseAuthException` codes directly.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({fb.FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
      : _auth = firebaseAuth ?? fb.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  UserEntity _mapUser(fb.User user) => UserEntity(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        isEmailVerified: user.emailVerified,
      );

  @override
  Stream<UserEntity?> get authStateChanges =>
      _auth.authStateChanges().map((user) => user == null ? null : _mapUser(user));

  @override
  UserEntity? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Future<Result<UserEntity>> signInWithEmail({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return Result.success(_mapUser(credential.user!));
    } on fb.FirebaseAuthException catch (e) {
      return Result.failure(Failure(_mapAuthError(e), code: e.code));
    } catch (_) {
      return const Result.failure(Failure('Unable to sign in. Please try again.'));
    }
  }

  @override
  Future<Result<UserEntity>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await credential.user?.updateDisplayName(displayName);
      await credential.user?.sendEmailVerification();
      return Result.success(_mapUser(credential.user!).copyWith(displayName: displayName));
    } on fb.FirebaseAuthException catch (e) {
      return Result.failure(Failure(_mapAuthError(e), code: e.code));
    } catch (_) {
      return const Result.failure(Failure('Unable to create account. Please try again.'));
    }
  }

  @override
  Future<Result<UserEntity>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Result.failure(Failure('Google sign-in was cancelled.'));
      }
      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      return Result.success(_mapUser(userCredential.user!));
    } catch (_) {
      return const Result.failure(Failure('Google sign-in failed. Please try again.'));
    }
  }

  @override
  Future<Result<UserEntity>> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final oauthCredential = fb.OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      final userCredential = await _auth.signInWithCredential(oauthCredential);
      return Result.success(_mapUser(userCredential.user!));
    } catch (_) {
      return const Result.failure(Failure('Apple sign-in failed. Please try again.'));
    }
  }

  @override
  Future<Result<UserEntity>> continueAsGuest() async {
    try {
      final credential = await _auth.signInAnonymously();
      return Result.success(
        UserEntity(id: credential.user!.uid, email: '', isGuest: true),
      );
    } catch (_) {
      return const Result.failure(Failure('Unable to continue as guest right now.'));
    }
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return const Result.success(null);
    } on fb.FirebaseAuthException catch (e) {
      return Result.failure(Failure(_mapAuthError(e), code: e.code));
    }
  }

  @override
  Future<Result<void>> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return const Result.success(null);
    } catch (_) {
      return const Result.failure(Failure('Unable to send verification email.'));
    }
  }

  @override
  Future<Result<void>> updateProfile({String? displayName, String? photoUrl}) async {
    try {
      await _auth.currentUser?.updateDisplayName(displayName);
      if (photoUrl != null) await _auth.currentUser?.updatePhotoURL(photoUrl);
      return const Result.success(null);
    } catch (_) {
      return const Result.failure(Failure('Unable to update profile.'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
      return const Result.success(null);
    } catch (_) {
      return const Result.failure(Failure('Unable to sign out.'));
    }
  }

  String _mapAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with that email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with that email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
