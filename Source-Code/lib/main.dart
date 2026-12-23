import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/local_bill_repository.dart';
import 'state/bill_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final repository = LocalBillRepository(prefs);

  final settingsController = SettingsController(repository);
  await settingsController.initialize();

  final billController = BillController(repository);
  await billController.initialize(
    seedIfEmpty: !settingsController.hasSeededDemoData,
  );
  if (!settingsController.hasSeededDemoData) {
    await settingsController.markDemoDataSeeded();
  }

  runApp(
    BillBoxApp(
      billController: billController,
      settingsController: settingsController,
    ),
  );
}
