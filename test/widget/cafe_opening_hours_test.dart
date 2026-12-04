import 'package:cafind/core/constants/app_theme.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';
import 'package:cafind/presentation/screens/detail/cafe_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Detail extends CafeDetailNotifier {
  _Detail(this.hours) : super('hours-test');
  final String? hours;

  @override
  Future<CafeEntity> build() async => CafeEntity(
    id: cafeId,
    name: 'Cafe Uji',
    address: 'Jl. Malang',
    latitude: -7.96,
    longitude: 112.63,
    rating: 5,
    reviewCount: 45,
    openingHours: hours,
    priceRange:
        'Rp 25.000 sampai Rp 150.000 per orang, tergantung menu yang dipilih',
  );
}

void main() {
  Future<void> open(
    WidgetTester tester,
    String? hours, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(960, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cafeDetailProvider('hours-test').overrideWith(() => _Detail(hours)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const CafeDetailScreen(cafeId: 'hours-test'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const days = [
    'Sabtu: 08.00–21.00',
    'Minggu: 08.00–21.00',
    'Senin: Tutup',
    'Selasa: 08.00–12.00 14.00–21.00',
    'Rabu: 08.00–21.00',
    'Kamis: 08.00–21.00',
    'Jumat: Buka 24 jam',
  ];

  testWidgets(
    'weekly DB string renders all days without overflow on a narrow screen',
    (tester) async {
      await open(tester, '${days.join('; ')};', textScale: 1.4);
      final schedule = find.text(days.join('\n'));
      expect(schedule, findsOneWidget);
      expect(tester.getSize(schedule).height, greaterThan(100));
      expect(tester.getRect(schedule).right, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('existing line breaks and long free text remain visible and wrap', (
    tester,
  ) async {
    const longHours =
        'Jam operasional bisa berubah pada hari libur nasional. Hubungi cafe untuk memastikan jadwal kunjunganmu.';
    await open(tester, '  Senin: 08.00–21.00;\r\n\r\n$longHours  ');
    final schedule = find.text('Senin: 08.00–21.00\n$longHours');
    expect(schedule, findsOneWidget);
    expect(tester.getRect(schedule).right, lessThanOrEqualTo(320));
    expect(tester.getSize(schedule).height, greaterThan(40));
    expect(tester.takeException(), isNull);
  });

  for (final hours in <String?>[null, ' ; \r\n ']) {
    testWidgets(
      'missing or empty schedule shows a useful placeholder: $hours',
      (tester) async {
        await open(tester, hours);
        expect(find.text('Jadwal belum tersedia'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
