import 'package:grow/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder landing screen until the core game loop is designed.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: .min,
            children: [
              Text(l10n.homeEmptyTitle, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                l10n.homeEmptyBody,
                style: textTheme.bodyMedium,
                textAlign: .center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
