/// Cafind — Auth Provider
/// ========================
/// Single source of truth for Firebase authentication state.
///
/// Architecture note:
///   [authStateProvider]    — `StreamProvider<User?>` (reactive to sign-in/out)
///   [signInWithGoogle]     — helper that returns `Future<UserCredential?>`
///   [signInAnonymously]    — helper for testing without real credentials
///   [linkGoogleAccount]    — upgrades anonymous → Google account (TC-05)
///
/// The GoRouter in app_router.dart watches [authStateProvider] via a
/// ChangeNotifier bridge and re-runs redirect logic on every emission.
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Auth State Stream
// ─────────────────────────────────────────────────────────────────────────────

/// Listens to Firebase auth state changes.
///
/// Emits:
///   - `User`  — a signed-in user object (has uid, email, displayName, etc.)
///   - `null`  — no user signed in
///
/// This provider is the *only* place the app reads auth state.
/// The router, profile screen, and any conditional UI all watch this.
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ─────────────────────────────────────────────────────────────────────────────
// Convenience Providers (expose the current user synchronously)
// ─────────────────────────────────────────────────────────────────────────────

/// Returns the current `User` or null without subscribing to the stream.
/// Use [authStateProvider] in the UI for reactive updates.
final currentUserProvider = Provider<User?>((ref) {
  // .value returns T? (null when loading or error) — safe for User? type
  return ref.watch(authStateProvider).value;
});

/// True while the auth state is still loading for the first time.
final authLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isLoading;
});

// ─────────────────────────────────────────────────────────────────────────────
// Sign-In Helpers
// ─────────────────────────────────────────────────────────────────────────────

/// Signs in with a Google account.
///
/// Flow:
///   1. Open Google Sign-In bottom sheet via [GoogleSignIn]
///   2. Exchange Google ID token for a Firebase [OAuthCredential]
///   3. Sign into Firebase — triggers [authStateProvider] to emit a [User]
///
/// Returns null if the user cancels the Google sign-in dialog.
Future<UserCredential?> signInWithGoogle({
  GoogleSignIn? googleSignIn,
  FirebaseAuth? firebaseAuth,
}) async {
  try {
    final credential = await _googleCredential(googleSignIn ?? _googleSignIn);
    if (credential == null) return null;
    return await (firebaseAuth ?? FirebaseAuth.instance).signInWithCredential(
      credential,
    );
  } on FirebaseAuthException catch (e) {
    debugPrint('Firebase Google sign-in failed: code=${e.code}');
    throw AuthException.fromFirebase(e);
  }
}

/// Signs in anonymously — useful for demo/testing without real credentials.
///
/// Anonymous users get a real Firebase UID and can be upgraded to a
/// permanent account later by linking a Google credential.
Future<UserCredential> signInAnonymously() async {
  try {
    return await FirebaseAuth.instance.signInAnonymously();
  } on FirebaseAuthException catch (e) {
    throw AuthException(e.code, e.message ?? 'Anonymous sign in failed');
  }
}

/// Signs out the current user from both Firebase and Google.
///
/// After this call, [authStateProvider] will emit [null], which triggers
/// the router to redirect to the login screen automatically.
Future<void> signOut() async {
  await _googleSignIn.signOut();
  await FirebaseAuth.instance.signOut();
}

// ─────────────────────────────────────────────────────────────────────────────
// TC-05: Guest → Google account upgrade
// ─────────────────────────────────────────────────────────────────────────────

/// Links a Google credential to the currently signed-in anonymous account.
///
/// This converts the anonymous user into a permanent Google-linked account,
/// preserving the existing UID so any server-side data is retained.
///
/// Throws [AuthException] if:
///   - No user is currently signed in.
///   - The user is not anonymous (already has a linked account).
///   - The Google sign-in is cancelled.
///   - Firebase linkWithCredential fails (e.g. account already exists).
Future<UserCredential?> linkGoogleAccount({
  GoogleSignIn? googleSignIn,
  FirebaseAuth? firebaseAuth,
}) async {
  final auth = firebaseAuth ?? FirebaseAuth.instance;
  final currentUser = auth.currentUser;

  if (currentUser == null) {
    throw const AuthException(
      'no-user',
      'Tidak ada pengguna yang sedang masuk.',
    );
  }
  if (!currentUser.isAnonymous) {
    throw const AuthException(
      'already-linked',
      'Akun sudah terhubung dengan Google.',
    );
  }

  try {
    final credential = await _googleCredential(googleSignIn ?? _googleSignIn);
    if (credential == null) return null;
    try {
      // Preserve guest UID for a new Google account.
      return await currentUser.linkWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      if (error.code != 'credential-already-in-use') rethrow;
      // An existing Google account has its own UID and saved history.
      return await auth.signInWithCredential(credential);
    }
  } on FirebaseAuthException catch (e) {
    debugPrint('Firebase Google account linking failed: code=${e.code}');
    throw AuthException.fromFirebase(e);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Auth Exception — clean error surface for the UI
// ─────────────────────────────────────────────────────────────────────────────

class AuthException implements Exception {
  final String code;
  final String message;

  const AuthException(this.code, this.message);

  factory AuthException.fromGooglePlatform(PlatformException error) {
    final status = _googleStatus(error);
    if (status == '10') {
      return const AuthException(
        'google-configuration-error',
        'Login Google belum dapat digunakan di versi aplikasi ini. Kamu bisa masuk sebagai tamu.',
      );
    }
    if (error.code == GoogleSignIn.kNetworkError || status == '7') {
      return const AuthException(
        'network-request-failed',
        'Tidak bisa terhubung ke Google. Periksa koneksi internet lalu coba lagi.',
      );
    }
    return AuthException(error.code, 'Login Google gagal. Coba lagi.');
  }

  factory AuthException.fromFirebase(FirebaseAuthException error) {
    final message = switch (error.code) {
      'network-request-failed' => 'Tidak bisa terhubung ke Google. Periksa koneksi internet lalu coba lagi.',
      'operation-not-allowed' =>
        'Login Google belum tersedia. Kamu bisa masuk sebagai tamu.',
      'user-disabled' => 'Akun ini dinonaktifkan. Gunakan akun Google lain.',
      'too-many-requests' =>
        'Terlalu banyak percobaan login. Tunggu sebentar lalu coba lagi.',
      'invalid-credential' =>
        'Sesi login Google tidak valid. Pilih akunmu dan coba lagi.',
      _ => 'Login Google gagal. Coba lagi.',
    };
    return AuthException(error.code, message);
  }

  @override
  String toString() => 'AuthException($code): $message';
}

final _googleSignIn = GoogleSignIn();

final googleSignInActionProvider = Provider<Future<UserCredential?> Function()>(
  (ref) {
    return () => signInWithGoogle();
  },
);

Future<OAuthCredential?> _googleCredential(GoogleSignIn googleSignIn) async {
  try {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    if (googleAuth.idToken == null || googleAuth.idToken!.isEmpty) {
      throw const AuthException(
        'missing-google-id-token',
        'Login Google belum dapat digunakan di versi aplikasi ini. Kamu bisa masuk sebagai tamu.',
      );
    }
    return GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
  } on PlatformException catch (error) {
    if (error.code == GoogleSignIn.kSignInCanceledError) return null;
    // Log error identifiers only; never log OAuth tokens or account details.
    final status = _googleStatus(error);
    debugPrint(
      'Google sign-in failed: platform=${error.code}, status=${status ?? 'unknown'}',
    );
    throw AuthException.fromGooglePlatform(error);
  }
}

String? _googleStatus(PlatformException error) {
  return RegExp(r'(?:ApiException:\s*|statusCode[=:]\s*)(\d+)')
      .firstMatch(error.message ?? '')
      ?.group(1);
}
