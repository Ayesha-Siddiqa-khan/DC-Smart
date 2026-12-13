import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'features/shell/presentation/app_shell.dart';
import 'providers.dart';

class DcSmartApp extends ConsumerWidget {
  const DcSmartApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'DC Smart',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light).copyWith(
        textTheme: readableText(buildAppTheme(Brightness.light).textTheme),
      ),
      darkTheme: buildAppTheme(Brightness.dark).copyWith(
        textTheme: readableText(buildAppTheme(Brightness.dark).textTheme),
      ),
      themeMode: mode,
      home: const AppShell(),
    );
  }
}

class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = buildAppTheme(Brightness.light);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        appBar: AppBar(title: const Text('DC Smart could not start')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, size: 40, color: Brand.green),
                  const SizedBox(height: 12),
                  SelectableText(message, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  Text(
                    'No data was changed. Check that the application folder is writable '
                    'and that the bundled Gazette assets are intact, then start again.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
