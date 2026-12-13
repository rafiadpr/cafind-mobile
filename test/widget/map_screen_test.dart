import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';
import 'package:cafind/presentation/screens/map/map_screen.dart';

class MockGeolocatorPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements GeolocatorPlatform {}

class FakeLocationSettings extends Fake implements LocationSettings {}

Widget _testApp({List<CafeEntity> cafes = const []}) => ProviderScope(
      overrides: [
        cafeListProvider.overrideWith(() => _TestCafeListNotifier(cafes)),
        mapCafesProvider.overrideWith(() => _TestMapCafesNotifier(cafes)),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const MapScreen(),
      ),
    );

void main() {
  group('TS-04 — TC-17 | OpenStreetMap Screen', () {
    testWidgets('TC-17: FlutterMap widget is rendered', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(
        find.byType(FlutterMap),
        findsOneWidget,
        reason: 'TC-17: OpenStreetMap must render on the map tab',
      );
    });

    testWidgets('TC-17: "Cafe Map" overlay text is present', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(
        find.text('Cafe Map'),
        findsOneWidget,
        reason: 'TC-17: "Cafe Map" overlay label must be visible',
      );
    });

    testWidgets('TC-17: TileLayer is present (OpenStreetMap tiles)', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(
        find.byType(TileLayer),
        findsWidgets,
        reason: 'TC-17: OSM tile layer must be configured',
      );
    });

    testWidgets('TC-17: MarkerLayer is present (cafe pinpoints)', (tester) async {
      final cafes = [
        const CafeEntity(
          id: 'map-001',
          name: 'Map Test Cafe',
          address: 'Jl. Sleman',
          latitude: -7.750,
          longitude: 110.390,
          rating: 4.5,
          reviewCount: 10,
        ),
      ];
      await tester.pumpWidget(_testApp(cafes: cafes));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.byType(MarkerLayer),
        findsWidgets,
        reason: 'TC-17: Cafe pinpoint markers must be rendered on the map',
      );
    });

    late MockGeolocatorPlatform mockGeolocatorPlatform;

    setUpAll(() {
      registerFallbackValue(FakeLocationSettings());
    });

    setUp(() {
      mockGeolocatorPlatform = MockGeolocatorPlatform();
      GeolocatorPlatform.instance = mockGeolocatorPlatform;
    });

    testWidgets('TC-17: recenter button (my_location) is present', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);
    });

    testWidgets('map controls have labels and 48 dp touch targets', (tester) async {
      await tester.pumpWidget(_testApp());
      await tester.pump();

      final refresh = find.widgetWithIcon(IconButton, Icons.refresh_rounded);
      final location = find.widgetWithIcon(IconButton, Icons.my_location_rounded);
      expect(tester.widget<IconButton>(refresh).tooltip, 'Perbarui kafe di peta');
      expect(tester.widget<IconButton>(location).tooltip, 'Lokasi Saya');
      for (final button in [refresh, location]) {
        expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('TC-17: tapping recenter when GPS disabled shows warning snackbar', (tester) async {
      when(() => mockGeolocatorPlatform.isLocationServiceEnabled())
          .thenAnswer((_) async => false);

      await tester.pumpWidget(_testApp());
      await tester.pump();

      await tester.tap(find.byKey(const Key('my_location_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Layanan lokasi (GPS) tidak aktif. Silakan aktifkan GPS.'),
        findsOneWidget,
      );
    });

    testWidgets('TC-17: tapping recenter when permission denied shows denied snackbar', (tester) async {
      when(() => mockGeolocatorPlatform.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => mockGeolocatorPlatform.checkPermission())
          .thenAnswer((_) async => LocationPermission.denied);
      when(() => mockGeolocatorPlatform.requestPermission())
          .thenAnswer((_) async => LocationPermission.denied);

      await tester.pumpWidget(_testApp());
      await tester.pump();

      await tester.tap(find.byKey(const Key('my_location_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Izin akses lokasi ditolak.'), findsOneWidget);
    });

    testWidgets('TC-17: tapping recenter when permission deniedForever shows app settings snackbar', (tester) async {
      when(() => mockGeolocatorPlatform.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => mockGeolocatorPlatform.checkPermission())
          .thenAnswer((_) async => LocationPermission.deniedForever);

      await tester.pumpWidget(_testApp());
      await tester.pump();

      await tester.tap(find.byKey(const Key('my_location_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.textContaining('Izin lokasi ditolak permanen'),
        findsOneWidget,
      );
    });

    testWidgets('TC-17: tapping recenter with location enabled renders user location marker', (tester) async {
      when(() => mockGeolocatorPlatform.isLocationServiceEnabled())
          .thenAnswer((_) async => true);
      when(() => mockGeolocatorPlatform.checkPermission())
          .thenAnswer((_) async => LocationPermission.always);
      when(() => mockGeolocatorPlatform.getCurrentPosition(
            locationSettings: any(named: 'locationSettings'),
          )).thenAnswer((_) async => Position(
            latitude: -7.9650,
            longitude: 112.6300,
            timestamp: DateTime.now(),
            accuracy: 5.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          ));

      await tester.pumpWidget(_testApp());
      await tester.pump();

      await tester.tap(find.byKey(const Key('my_location_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // User location marker with tooltip 'Lokasi Anda' should appear
      expect(find.byTooltip('Lokasi Anda'), findsOneWidget);
    });
  });
}

// ─── Test notifier ─────────────────────────────────────────────────────────────

class _TestCafeListNotifier extends CafeListNotifier {
  final List<CafeEntity> _cafes;
  _TestCafeListNotifier(this._cafes);

  @override
  Future<List<CafeEntity>> build() async => _cafes;

  @override
  Future<void> loadMore() async {}

  @override
  Future<void> refresh({bool shuffle = false}) async {}

  @override
  Future<void> refreshRandomFeed() async {}
}

class _TestMapCafesNotifier extends MapCafesNotifier {
  final List<CafeEntity> _cafes;
  _TestMapCafesNotifier(this._cafes);

  @override
  Future<List<CafeEntity>> build() async => _cafes;

  @override
  Future<void> refresh() async {}
}
