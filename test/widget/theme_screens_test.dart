import 'package:cafind/core/constants/app_colors.dart';
import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/presentation/providers/auth_provider.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';
import 'package:cafind/presentation/providers/theme_provider.dart';
import 'package:cafind/presentation/screens/detail/cafe_detail_screen.dart';
import 'package:cafind/presentation/screens/map/map_screen.dart';
import 'package:cafind/presentation/screens/profile/profile_screen.dart';
import 'package:cafind/presentation/widgets/star_rating.dart';
import 'package:cafind/presentation/widgets/themed_map_tile_layer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import '../helpers/search_history_fakes.dart';

const _cafe = CafeEntity(
  id: 'theme-cafe',
  name: 'Cafe Uji',
  address: 'Jl. Malang No. 1',
  latitude: -7.9628,
  longitude: 112.6278,
  rating: 4.5,
  reviewCount: 123,
  openingHours: 'Senin: 07.00–23.00',
  priceRange: 'Rp 20–50 rb',
  categories: ['WFC'],
  absa: [
    AspectSentiment(aspect: 'wifi', sentiment: 'neutral', confidence: 0.9),
  ],
);

class _Detail extends CafeDetailNotifier {
  _Detail() : super(_cafe.id);
  @override
  Future<CafeEntity> build() async => _cafe;
}

class _MapCafes extends MapCafesNotifier {
  @override
  Future<List<CafeEntity>> build() async => [_cafe];
}

double _contrast(Color text, Color background) {
  final a = Color.alphaBlend(text, background).computeLuminance();
  final b = background.computeLuminance();
  return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}

Color _textColor(WidgetTester tester, String text) {
  final finder = find.text(text);
  final widget = tester.widget<Text>(finder);
  return widget.style?.color ??
      DefaultTextStyle.of(tester.element(finder)).style.color!;
}

void main() {
  Future<ProviderContainer> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(
          (ref) => Stream.value(historyTestUser()),
        ),
        cafeDetailProvider(_cafe.id).overrideWith(_Detail.new),
        mapCafesProvider.overrideWith(_MapCafes.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ref.watch(themeModeProvider),
            home: page,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> switchTheme(
    WidgetTester tester,
    ProviderContainer container,
    ThemeMode mode,
  ) async {
    container.read(themeModeProvider.notifier).setThemeMode(mode);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'profile identity remains readable while switching light and dark themes',
    (tester) async {
      final container = await open(tester, const ProfileScreen());
      for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.light]) {
        await switchTheme(tester, container, mode);
        final light = mode == ThemeMode.light;
        final background = light
            ? AppColors.lightBackground
            : AppColors.darkBackground;
        expect(
          _contrast(_textColor(tester, 'Pengguna Uji'), background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(_textColor(tester, 'uji@example.com'), background),
          greaterThanOrEqualTo(4.5),
        );
        final uidFinder = find.text('UID: google-a');
        final chip = tester
            .widgetList<Container>(
              find.ancestor(of: uidFinder, matching: find.byType(Container)),
            )
            .map((container) => container.decoration)
            .whereType<BoxDecoration>()
            .singleWhere(
              (decoration) =>
                  decoration.borderRadius == BorderRadius.circular(20),
            );
        expect(
          chip.color,
          light
              ? AppColors.lightSurfaceElevated
              : AppColors.darkSurfaceElevated,
        );
        expect(
          _contrast(_textColor(tester, 'UID: google-a'), chip.color!),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );

  testWidgets(
    'detail background and rating follow theme and map toggles its dark filter',
    (tester) async {
      final container = await open(
        tester,
        CafeDetailScreen(cafeId: _cafe.id),
      );
      for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.light]) {
        await switchTheme(tester, container, mode);
        final light = mode == ThemeMode.light;
        final background = light
            ? AppColors.lightBackground
            : AppColors.darkBackground;
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          background,
        );
        expect(
          _contrast(_textColor(tester, _cafe.name), background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(_textColor(tester, _cafe.address), background),
          greaterThanOrEqualTo(4.5),
        );
        expect(find.byType(StarRating), findsOneWidget);
        expect(
          _contrast(_textColor(tester, '4.5'), background),
          greaterThanOrEqualTo(4.5),
        );
        final tiles = find.descendant(
          of: find.byType(ThemedMapTileLayer),
          matching: find.byType(ColorFiltered),
        );
        expect(tiles, light ? findsNothing : findsOneWidget);
      }
      await tester.scrollUntilVisible(
        find.text('WiFi'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final neutral = _textColor(tester, 'WiFi');
      final chipBackground = Color.alphaBlend(
        neutral.withValues(alpha: 0.12),
        AppColors.lightBackground,
      );
      expect(_contrast(neutral, chipBackground), greaterThanOrEqualTo(4.5));
    },
  );

  testWidgets(
    'map theme changes preserve camera and keep marker labels readable',
    (tester) async {
      final container = await open(tester, const MapScreen());
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      map.mapController!.move(const LatLng(-7.96, 112.63), 14);
      for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.light]) {
        await switchTheme(tester, container, mode);
        final light = mode == ThemeMode.light;
        final tiles = find.descendant(
          of: find.byType(ThemedMapTileLayer),
          matching: find.byType(ColorFiltered),
        );
        expect(tiles, light ? findsNothing : findsOneWidget);
        final updatedMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
        expect(updatedMap.mapController!.camera.zoom, 14);
        expect(
          updatedMap.mapController!.camera.center.latitude,
          closeTo(-7.96, 0.00001),
        );
        final surface = light ? AppColors.lightSurface : AppColors.darkSurface;
        expect(
          _contrast(_textColor(tester, 'Cafe Uji'), surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(_textColor(tester, '4.5'), surface),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );
}
