import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryHistoryPreferences extends Fake implements SharedPreferencesAsync {
  final Map<String, String> values = {};
  final bool failWrites;

  MemoryHistoryPreferences({this.failWrites = false});

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    if (failWrites) throw StateError('Storage unavailable');
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async => values.remove(key);
}

class _User extends Mock implements User {}

class _UserInfo extends Mock implements UserInfo {}

User historyTestUser({
  String uid = 'google-a',
  bool guest = false,
  String provider = 'google.com',
}) {
  final user = _User();
  final info = _UserInfo();
  when(() => info.providerId).thenReturn(provider);
  when(() => user.uid).thenReturn(uid);
  when(() => user.isAnonymous).thenReturn(guest);
  when(() => user.providerData).thenReturn(guest ? [] : [info]);
  when(() => user.displayName).thenReturn('Pengguna Uji');
  when(() => user.email).thenReturn('uji@example.com');
  when(() => user.photoURL).thenReturn(null);
  return user;
}
