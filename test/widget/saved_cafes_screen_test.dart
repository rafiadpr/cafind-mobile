import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/domain/repositories/cafe_repository.dart';
import 'package:cafind/domain/usecases/cafe_usecases.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';
import 'package:cafind/presentation/providers/saved_cafes_provider.dart';
import 'package:cafind/presentation/screens/home/home_screen.dart';
import 'package:cafind/presentation/screens/profile/saved_cafes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

const _cafe = CafeEntity(
  id: '48aead22-075b-4cdf-866c-621048e0ade1',
  name: 'Cafe dari API',
  address: 'Jl. Malang No. 10',
  latitude: -7.96,
  longitude: 112.63,
  rating: 4.6,
  reviewCount: 50,
);

class _Repository extends Mock implements CafeRepository {}

class _Feed extends CafeListNotifier {
  @override
  Future<List<CafeEntity>> build() async => [_cafe];
  void emptyFeed() => state = const AsyncData([]);
}

void main() {
  late _Repository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _Repository();
    when(() => repository.getCafeById(_cafe.id)).thenAnswer((_) async => _cafe);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        cafeListProvider.overrideWith(_Feed.new),
        getCafeByIdUseCaseProvider.overrideWithValue(
          GetCafeByIdUseCase(repository),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<GoRouter> open(
    WidgetTester tester, {
    String location = '/profile/saved',
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: '/profile/saved',
          builder: (_, _) => const SavedCafesScreen(),
        ),
        GoRoute(
          path: '/cafe/:id',
          builder: (_, state) =>
              Scaffold(body: Text('Detail ${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets(
    'bookmark from API feed appears in saved list even after feed changes',
    (tester) async {
      final router = await open(tester, location: '/home');
      await tester.tap(find.byTooltip('Simpan cafe'));
      await tester.pumpAndSettle();
      expect(container.read(savedCafesProvider), [_cafe.id]);
      (container.read(cafeListProvider.notifier) as _Feed).emptyFeed();
      router.push('/profile/saved');
      await tester.pumpAndSettle();
      expect(find.text(_cafe.name), findsOneWidget);
      expect(find.text(_cafe.address), findsOneWidget);
      verify(() => repository.getCafeById(_cafe.id)).called(1);
      await tester.tap(find.text(_cafe.name));
      await tester.pumpAndSettle();
      expect(find.text('Detail ${_cafe.id}'), findsOneWidget);
    },
  );

  testWidgets('removing saved cafe updates bookmark on home screen', (
    tester,
  ) async {
    container.read(savedCafesProvider.notifier).toggle(_cafe.id);
    final router = await open(tester);
    await tester.tap(find.byTooltip('Hapus dari tersimpan'));
    await tester.pumpAndSettle();
    expect(container.read(savedCafesProvider), isEmpty);
    expect(find.textContaining('Belum ada cafe tersimpan'), findsOneWidget);
    router.go('/home');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Simpan cafe'), findsOneWidget);
  });

  testWidgets(
    'one failed cafe does not hide others and can be retried or removed',
    (tester) async {
      const otherId = 'missing-api-cafe';
      var failed = true;
      when(() => repository.getCafeById(otherId)).thenAnswer((_) async {
        if (failed) throw Exception('offline');
        return const CafeEntity(
          id: otherId,
          name: 'Cafe pulih',
          address: 'Jl. Kedua',
          latitude: -7.97,
          longitude: 112.63,
          rating: 4,
          reviewCount: 10,
        );
      });
      container.read(savedCafesProvider.notifier).toggle(_cafe.id);
      container.read(savedCafesProvider.notifier).toggle(otherId);
      await open(tester);
      expect(find.text(_cafe.name), findsOneWidget);
      expect(find.text('Cafe gagal dimuat'), findsOneWidget);
      expect(find.textContaining('Belum ada cafe tersimpan'), findsNothing);
      failed = false;
      await tester.tap(find.byTooltip('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text('Cafe pulih'), findsOneWidget);
      expect(find.text(_cafe.name), findsOneWidget);
      final otherTile = find.ancestor(
        of: find.text('Cafe pulih'),
        matching: find.byType(ListTile),
      );
      await tester.tap(
        find.descendant(
          of: otherTile,
          matching: find.byTooltip('Hapus dari tersimpan'),
        ),
      );
      await tester.pumpAndSettle();
      expect(container.read(savedCafesProvider), [_cafe.id]);
    },
  );
}
