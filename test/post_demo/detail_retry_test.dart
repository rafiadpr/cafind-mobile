import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/presentation/providers/cafe_provider.dart';
import 'package:cafind/presentation/screens/detail/cafe_detail_screen.dart';
import 'package:cafind/domain/entities/cafe_entity.dart';

class OfflineDetailNotifier extends CafeDetailNotifier {
  final VoidCallback onBuild;
  OfflineDetailNotifier(this.onBuild) : super('offline');

  @override
  Future<CafeEntity> build() async {
    onBuild();
    throw StateError('offline');
  }
}

void main() {
  testWidgets('retry reloads a failed cafe detail request', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [cafeDetailProvider('offline').overrideWith(
        () => OfflineDetailNotifier(() => attempts++),
      )],
      child: const MaterialApp(home: CafeDetailScreen(cafeId: 'offline')),
    ));
    await tester.pump();
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(attempts, 1);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    await tester.pump();
    expect(attempts, 2);
  });
}
