import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';

/// OAuth user information
class OAuthUser {
  final String id;
  final String email;
  final String? name;
  final String? photoUrl;
  final String? idToken;
  final String? accessToken;

  const OAuthUser({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
    this.idToken,
    this.accessToken,
  });
}

/// OAuth service for handling Google and Apple sign-in
class OAuthService {
  OAuthService._();

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  /// Sign in with Google
  static Future<Result<OAuthUser>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      
      if (account == null) {
        return const Result.failure(
          Failure.network(message: 'Google sign-in was cancelled'),
        );
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      
      return Result.success(
        OAuthUser(
          id: account.id,
          email: account.email,
          name: account.displayName,
          photoUrl: account.photoUrl,
          idToken: auth.idToken,
          accessToken: auth.accessToken,
        ),
      );
    } catch (e) {
      return Result.failure(
        Failure.network(message: 'Google sign-in failed: ${e.toString()}'),
      );
    }
  }

  /// Sign in with Apple
  static Future<Result<OAuthUser>> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      return Result.success(
        OAuthUser(
          id: credential.userIdentifier ?? '',
          email: credential.email ?? '',
          name: credential.givenName != null && credential.familyName != null
              ? '${credential.givenName} ${credential.familyName}'
              : credential.givenName ?? credential.familyName,
          idToken: credential.identityToken,
          accessToken: credential.authorizationCode,
        ),
      );
    } catch (e) {
      if (e.toString().contains('cancelled') || e.toString().contains('canceled')) {
        return const Result.failure(
          Failure.network(message: 'Apple sign-in was cancelled'),
        );
      }
      return Result.failure(
        Failure.network(message: 'Apple sign-in failed: ${e.toString()}'),
      );
    }
  }

  /// Sign out from Google
  static Future<void> signOutGoogle() async {
    await _googleSignIn.signOut();
  }

  /// Check if user is signed in with Google
  static Future<bool> isSignedInWithGoogle() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Get current Google user
  static Future<GoogleSignInAccount?> getCurrentGoogleUser() async {
    return _googleSignIn.currentUser;
  }
}

