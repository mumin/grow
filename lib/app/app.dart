import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow/app/router.dart';
import 'package:grow/app/theme.dart';
import 'package:grow/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: wires up theming, localization and navigation.
class GrowApp extends ConsumerWidget {
  const GrowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
