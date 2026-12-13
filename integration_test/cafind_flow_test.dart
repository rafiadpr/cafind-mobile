import 'package:cafind/core/constants/api_endpoints.dart';
import 'package:cafind/main.dart' as cafind;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _cafe = 'Kafe PMPL Utara';
const _authHost = String.fromEnvironment(
  'PMPL_AUTH_HOST',
  defaultValue: '127.0.0.1',
);
const _authPort = int.fromEnvironment('PMPL_AUTH_PORT', defaultValue: 19099);
const _offline = bool.fromEnvironment('PMPL_OFFLINE');

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  final deadline = DateTime.now().add(const Duration(seconds: 35));
  while (finder.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 150));
  }
  expect(finder, findsWidgets);
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await waitFor(tester, finder);
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
  await tester.pump(const Duration(milliseconds: 250));
  final visible = finder.hitTestable();
  await waitFor(tester, visible);
  await tester.tap(visible.first);
  await tester.pump();
}

Future<void> scrollResultsTo(WidgetTester tester, Finder target, double delta) async {
  final list = find.byKey(const ValueKey('absa-filter-scroll'));
  final scrollable = find.descendant(
    of: list,
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: scrollable,
    duration: const Duration(milliseconds: 250),
  );
  await tester.pump();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Future<void> start() async {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'fake-api-key',
        appId: '1:1234567890:android:1234567890abcd',
        messagingSenderId: '1234567890',
        projectId: String.fromEnvironment(
          'PMPL_AUTH_PROJECT', defaultValue: 'demo-cafind-pmpl',
        ),
      ),
    );
    await FirebaseAuth.instance.useAuthEmulator(
      _authHost,
      _authPort,
      automaticHostMapping: false,
    );
    if (!_offline) {
      final reachable = await ApiEndpoints.discoverWorkingBaseUrl();
      expect(
        reachable,
        isNotNull,
        reason: 'API fixture PMPL tidak dapat dihubungi',
      );
    }
  }

  Future<void> enterAsGuest(WidgetTester tester) async {
    await FirebaseAuth.instance.signOut();
    await (await SharedPreferences.getInstance()).clear();
    await tester.pumpWidget(const ProviderScope(child: cafind.CafindApp()));
    await tap(tester, find.text('Lewati'));
    await tap(tester, find.text('Jelajahi Tanpa Akun'));
    await waitFor(tester, find.text('Eksplorasi'));
    expect(FirebaseAuth.instance.currentUser?.isAnonymous, isTrue);
  }

  Future<void> capture(WidgetTester tester, String name) async {
    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot(name);
  }

  if (_offline) {
    testWidgets(
      'E-MOB-07 koneksi terputus menampilkan galat dan tombol coba lagi',
      (tester) async {
        await start();
        await enterAsGuest(tester);
        await waitFor(
          tester,
          find.textContaining('Gagal terhubung ke server.'),
        );
        await tap(tester, find.text('Coba Lagi'));
        await waitFor(
          tester,
          find.textContaining('Gagal terhubung ke server.'),
        );
        await capture(tester, 'E-MOB-07-offline');
        debugPrint('PMPL_E2E_FINISHED');
      },
    );
    return;
  }

  testWidgets(
    'E-MOB-01 hingga 06 onboarding, kafe, pencarian, filter, bookmark, peta',
    (tester) async {
      await start();
      await enterAsGuest(tester);
      await waitFor(tester, find.text(_cafe));
      await tap(tester, find.text(_cafe));
      await waitFor(tester, find.text('Arahkan di Google Maps'));
      expect(find.text(_cafe), findsWidgets);
      debugPrint('E-MOB-01 tamu berhasil masuk dan feed tampil');
      debugPrint('E-MOB-02 detail kafe tampil');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Pencarian'));
      final query = find.byType(TextField);
      await waitFor(tester, query);
      await tester.enterText(query, 'Kafe PMPL Utara');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await waitFor(tester, find.text('Nama kafe cocok'));
      expect(find.text(_cafe), findsWidgets);
      debugPrint('E-MOB-03 pencarian menghasilkan kecocokan nama');
      await tap(tester, find.text('ABSA Filter'));
      final wifi = find.widgetWithText(FilterChip, 'wifi cepat');
      final price = find.widgetWithText(FilterChip, 'harga murah');
      await tap(tester, wifi);
      await scrollResultsTo(tester, find.text('Kafe PMPL Selatan'), 100);
      await scrollResultsTo(tester, price, -130);
      await tap(tester, price);
      await scrollResultsTo(tester, find.text('Cocok sebagian'), 100);
      await scrollResultsTo(tester, find.text('Cocok semua kriteria'), -100);
      expect(find.text('Cocok semua kriteria'), findsWidgets);
      debugPrint('E-MOB-04 filter satu dan dua kriteria menampilkan bukti');

      await tap(tester, find.text('Eksplorasi'));
      await waitFor(tester, find.text(_cafe));
      final cafeCard = find.ancestor(
        of: find.text(_cafe),
        matching: find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == '_CafeCard',
        ),
      );
      final bookmark = find.descendant(
        of: cafeCard,
        matching: find.byTooltip('Simpan cafe'),
      );
      await tap(tester, bookmark);
      await tap(tester, find.text('Profil'));
      await tap(tester, find.text('Cafe Tersimpan'));
      await waitFor(tester, find.text(_cafe));
      debugPrint('E-MOB-05 bookmark tampil di daftar tersimpan');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Peta'));
      await waitFor(tester, find.byType(FlutterMap));
      await tap(tester, find.byTooltip('Perbarui kafe di peta'));
      await waitFor(tester, find.text('Cafe Map'));
      final marker = find.byWidgetPredicate(
        (widget) => widget is MarkerLayer && widget.markers.length == 2,
      );
      await waitFor(tester, marker);
      await tap(tester, find.text(_cafe));
      await waitFor(tester, find.text('Arahkan di Google Maps'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await capture(tester, 'E-MOB-06-peta');
      await tap(tester, find.text('Eksplorasi'));
      await waitFor(tester, find.text(_cafe));
      debugPrint('E-MOB-06 peta, refresh, dan navigasi tab berhasil');

      debugPrint('PMPL_E2E_FINISHED');
    },
  );
}
