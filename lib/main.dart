import 'package:c_metric/app/app.dart';
import 'package:c_metric/dependencies.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';
  final dependencies = Dependencies.create();
  runApp(CMetricApp(dependencies: dependencies));
}
