import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grow/features/home/presentation/home_screen.dart';

/// Every route in the app. Navigate with `context.go(AppRoute.home.path)`,
/// never with a hard-coded path string.
enum AppRoute {
  home('/');

  const AppRoute(this.path);

  final String path;
}

/// The app's single [GoRouter]. Add every new screen to `routes` below.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoute.home.path,
    routes: [
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
