import 'package:c_metric/app/app.dart';
import 'package:c_metric/dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    Intl.defaultLocale = 'id_ID';
  });

  testWidgets('CMetricApp renders login screen when signed out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dependencies = Dependencies.create(useMock: true);

    await tester.pumpWidget(CMetricApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke C-Metric'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(360, 800), Size(1280, 800)]) {
    testWidgets(
      'Demo complete account navigates all 4 tabs without overflow at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final dependencies = Dependencies.create(useMock: true);
        await tester.pumpWidget(CMetricApp(dependencies: dependencies));
        await tester.pumpAndSettle();

        final demoFinder = find.text('PT Nusantara Kimia Industri');
        await tester.ensureVisible(demoFinder);
        await tester.tap(demoFinder);
        await tester.pumpAndSettle();

        expect(find.text('Dasbor Emisi Karbon'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Kalkulator'));
        await tester.pumpAndSettle();
        expect(find.text('Kalkulator Emisi'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Rencana'));
        await tester.pumpAndSettle();
        expect(find.text('Target & Rekomendasi'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Profil'));
        await tester.pumpAndSettle();
        expect(find.text('Profil Perusahaan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
