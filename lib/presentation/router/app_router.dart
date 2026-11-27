import 'package:go_router/go_router.dart';
import '../../data/models/movie.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/movie_detail/movie_detail_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: '/movies/:id',
        builder: (context, state) {
          final idStr = state.pathParameters['id'] ?? '0';
          final movieId = int.tryParse(idStr) ?? 0;
          final movie = state.extra as Movie?;
          return MovieDetailScreen(
            movieId: movieId,
            initialMovie: movie,
          );
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
    ],
  );
}
