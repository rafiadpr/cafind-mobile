import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cafind/presentation/widgets/cafe_load_state.dart';

void main() {
  testWidgets('long messages fit a small screen and retry works', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var retries = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: CafeLoadState(
      message: List.filled(20, 'Koneksi belum tersedia.').join(' '),
      onRetry: () => retries++,
    ))));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Coba Lagi'));
    await tester.tap(find.text('Coba Lagi'));
    expect(retries, 1);
  });
}
