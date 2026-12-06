import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loads Rive's native engine (a WASM download on web). Returns false on
  // failure; the app still starts, only Rive animations won't render.
  await RiveNative.init();
  runApp(const ProviderScope(child: GrowApp()));
}
