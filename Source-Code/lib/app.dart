import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/home_shell.dart';
import 'state/bill_controller.dart';
import 'state/settings_controller.dart';

/// Root Material 3 application wiring BillBox themes and offline controllers.
class BillBoxApp extends StatelessWidget {
  const BillBoxApp({
    super.key,
    required this.billController,
    required this.settingsController,
  });

  final BillController billController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: 'BillBox',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settingsController.themeMode,
          home: HomeShell(
            billController: billController,
            settingsController: settingsController,
          ),
        );
      },
    );
  }
}
