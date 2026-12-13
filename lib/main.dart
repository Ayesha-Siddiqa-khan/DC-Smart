import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'app_bootstrap.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final bootstrap = await bootstrapApp();
    runApp(
      ProviderScope(
        overrides: [bootstrapProvider.overrideWithValue(bootstrap)],
        child: const DcSmartApp(),
      ),
    );
  } catch (error) {
    final message = await describeStartupFailure(error);
    runApp(StartupFailureApp(message: message));
  }
}
