import 'package:equatable/equatable.dart';

/// Domain-level representation of an authenticated (or guest) user.
/// Kept independent of Firebase's `User` type so the rest of the app
/// never imports `firebase_auth` directly.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isEmailVerified = false,
    this.isGuest = false,
    this.currency = 'USD',
    this.preferredLanguage = 'en',
  });

  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isEmailVerified;
  final bool isGuest;
  final String currency;
  final String preferredLanguage;

  static const guest = UserEntity(id: 'guest', email: '', isGuest: true);

  UserEntity copyWith({
    String? displayName,
    String? photoUrl,
    bool? isEmailVerified,
    String? currency,
    String? preferredLanguage,
  }) {
    return UserEntity(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isGuest: isGuest,
      currency: currency ?? this.currency,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }

  @override
  List<Object?> get props => [id, email, displayName, photoUrl, isEmailVerified, isGuest, currency, preferredLanguage];
}
