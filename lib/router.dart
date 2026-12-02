
import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'home_page.dart';
import 'fav_page.dart';
import 'login_page.dart';

final router = GoRouter(
  initialLocation: '/login',

  refreshListenable: authController,

  redirect: (context, state) {
    final isLoggedIn = authController.currentUser != null;
    final isLoginPage = state.matchedLocation == '/login';

    if (!isLoggedIn && !isLoginPage) {
      return '/login';
    }

    if (isLoggedIn && isLoginPage) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/fav',
      builder: (context, state) => const FavPage(),
    ),
  ],
);
