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
Future<UserCredential?> signInWithGoogle() async {
  try {
    // Trigger the Google authentication flow
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null; // User cancelled

    // Obtain the Google auth tokens
    final googleAuth = await googleUser.authentication;

    // Create a Firebase credential from the Google tokens
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Sign into Firebase with the credential
    return await FirebaseAuth.instance.signInWithCredential(credential);
  } on FirebaseAuthException catch (e) {
    // Re-throw with a cleaner message for the UI layer
    throw AuthException(e.code, e.message ?? 'Sign in failed');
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
  await GoogleSignIn().signOut();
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
Future<UserCredential?> linkGoogleAccount() async {
  final currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser == null) {
    throw const AuthException('no-user', 'Tidak ada pengguna yang sedang masuk.');
  }
  if (!currentUser.isAnonymous) {
    throw const AuthException(
        'already-linked', 'Akun sudah terhubung dengan Google.');
  }

  try {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null; // User cancelled

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Link (not sign-in) — preserves the anonymous UID
    return await currentUser.linkWithCredential(credential);
  } on FirebaseAuthException catch (e) {
    throw AuthException(e.code, e.message ?? 'Account linking failed');
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Auth Exception — clean error surface for the UI
// ─────────────────────────────────────────────────────────────────────────────

class AuthException implements Exception {
  final String code;
  final String message;

  const AuthException(this.code, this.message);

  @override
  String toString() => 'AuthException($code): $message';
}
