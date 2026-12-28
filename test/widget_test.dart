import 'package:c_metric/app/app.dart';
import 'package:c_metric/dependencies.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CMetricApp renders login screen when signed out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID');
    Intl.defaultLocale = 'id_ID';

    final dependencies = Dependencies.create(useMock: true);
    await tester.pumpWidget(CMetricApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke C-Metric'), findsOneWidget);
  });
}
