import 'package:cafind/presentation/providers/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';

class _Google extends Mock implements GoogleSignIn {}

class _Account extends Mock implements GoogleSignInAccount {}

class _Tokens extends Mock implements GoogleSignInAuthentication {}

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Result extends Mock implements UserCredential {}

void main() {
  late _Google google;
  late _Auth auth;
  late _Account account;
  late _Tokens tokens;
  late _Result result;

  setUpAll(
    () => registerFallbackValue(
      GoogleAuthProvider.credential(idToken: 'test-token'),
    ),
  );
  setUp(() {
    google = _Google();
    auth = _Auth();
    account = _Account();
    tokens = _Tokens();
    result = _Result();
    when(() => google.signIn()).thenAnswer((_) async => account);
    when(() => account.authentication).thenAnswer((_) async => tokens);
    when(() => tokens.idToken).thenReturn('test-id-token');
    when(() => tokens.accessToken).thenReturn('test-access-token');
    when(() => auth.signInWithCredential(any()))
        .thenAnswer((_) async => result);
  });

  test('Google tokens are exchanged for a Firebase session', () async {
    expect(
      await signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
      result,
    );
    final credential =
        verify(() => auth.signInWithCredential(captureAny())).captured.single
            as OAuthCredential;
    expect(credential.providerId, 'google.com');
    expect(credential.idToken, 'test-id-token');
  });

  test('canceling account picker never attempts Firebase sign-in', () async {
    when(() => google.signIn()).thenAnswer((_) async => null);
    expect(
      await signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
      isNull,
    );
    verifyNever(() => auth.signInWithCredential(any()));
  });

  test('platform cancellation is also treated as a canceled login', () async {
    when(() => google.signIn())
        .thenThrow(PlatformException(code: GoogleSignIn.kSignInCanceledError));
    expect(
      await signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
      isNull,
    );
    verifyNever(() => auth.signInWithCredential(any()));
  });

  test('Android ApiException 10 surfaces a configuration error', () async {
    when(() => google.signIn()).thenThrow(
      PlatformException(
        code: 'sign_in_failed',
        message: 'com.google.android.gms.common.api.ApiException: 10:',
      ),
    );
    await expectLater(
      signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
      throwsA(
        isA<AuthException>().having(
          (error) => error.code,
          'code',
          'google-configuration-error',
        ),
      ),
    );
    verifyNever(() => auth.signInWithCredential(any()));
  });

  test('network errors have an actionable Indonesian message', () async {
    when(() => google.signIn()).thenThrow(
      PlatformException(code: 'network_error', message: 'ApiException: 7:'),
    );
    await expectLater(
      signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          contains('Periksa koneksi internet'),
        ),
      ),
    );
  });

  test(
    'missing Google ID token is rejected before Firebase exchange',
    () async {
      when(() => tokens.idToken).thenReturn(null);
      await expectLater(
        signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
        throwsA(
          isA<AuthException>().having(
            (error) => error.code,
            'code',
            'missing-google-id-token',
          ),
        ),
      );
      verifyNever(() => auth.signInWithCredential(any()));
    },
  );

  test(
    'disabled Google provider is distinguished from generic failure',
    () async {
      when(() => auth.signInWithCredential(any()))
          .thenThrow(FirebaseAuthException(code: 'operation-not-allowed'));
      await expectLater(
        signInWithGoogle(googleSignIn: google, firebaseAuth: auth),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            contains('Login Google belum tersedia'),
          ),
        ),
      );
    },
  );

  test('guest links a new Google account without changing guest UID', () async {
    final guest = _User();
    when(() => auth.currentUser).thenReturn(guest);
    when(() => guest.isAnonymous).thenReturn(true);
    when(() => guest.linkWithCredential(any())).thenAnswer((_) async => result);
    expect(
      await linkGoogleAccount(googleSignIn: google, firebaseAuth: auth),
      result,
    );
    verify(() => guest.linkWithCredential(any())).called(1);
    verifyNever(() => auth.signInWithCredential(any()));
  });

  test(
    'guest selecting an existing Google account signs into that account',
    () async {
      final guest = _User();
      when(() => auth.currentUser).thenReturn(guest);
      when(() => guest.isAnonymous).thenReturn(true);
      when(() => guest.linkWithCredential(any()))
          .thenThrow(FirebaseAuthException(code: 'credential-already-in-use'));
      expect(
        await linkGoogleAccount(googleSignIn: google, firebaseAuth: auth),
        result,
      );
      verify(() => auth.signInWithCredential(any())).called(1);
    },
  );
}
