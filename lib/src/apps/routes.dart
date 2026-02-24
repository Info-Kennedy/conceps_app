import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/common/model/model.dart';
import 'package:conceps/src/common/widgets/file_not_found.dart';
import 'package:conceps/src/splash/view/splash_view.dart';
import 'package:conceps/src/onboarding/view/onboarding_view.dart';
import 'package:conceps/src/auth/view/login_view.dart';
import 'package:conceps/src/auth/view/otp_view.dart';
import 'package:conceps/src/auth/view/name_entry_view.dart';
import 'package:conceps/src/auth/view/congratulations_view.dart';
import 'package:conceps/src/home/view/home_view.dart';
import 'package:conceps/src/game/view/game_view.dart';
import 'package:conceps/src/profile/view/profile_view.dart';
import 'package:conceps/src/notification/view/notifications_view.dart';
import 'package:conceps/src/category/view/category_detail_view.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Routes {
  Routes._internal();
  static final Routes _instance = Routes._internal();
  factory Routes() => _instance;

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  late final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouteNames.splash,
    observers: [FirebaseAnalyticsObserver(analytics: _analytics)],
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final isLoggedIn = user != null;
      final location = state.uri.path;

      final authScreens = [
        RouteNames.login,
        RouteNames.register,
        RouteNames.otp,
        RouteNames.onboarding,
        RouteNames.authName,
        RouteNames.authCongratulations,
      ];

      final isOnAuthScreen = authScreens.any((r) => location.startsWith(r));

      if (isLoggedIn && isOnAuthScreen) {
        return RouteNames.dashboard;
      }

      return null;
    },
    routes: configuredRoutes,
    errorBuilder: errorBuilder,
  );

  List<RouteBase> get configuredRoutes => [
    GoRoute(
      name: RouteNames.splash,
      path: '/',
      builder: (context, state) => const SplashView(),
    ),
    GoRoute(
      name: RouteNames.onboarding,
      path: '/onboarding',
      builder: (context, state) => const OnboardingView(),
    ),
    GoRoute(
      name: RouteNames.login,
      path: '/login',
      builder: (context, state) => const LoginView(),
    ),
    GoRoute(
      name: RouteNames.register,
      path: '/register',
      builder: (context, state) => const LoginView(),
    ),
    GoRoute(
      name: RouteNames.otp,
      path: '/otp',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return OtpView(
          name: extra?['name'],
          phoneNumber: extra?['phone'] ?? '',
          verificationId: extra?['verificationId'] ?? '',
        );
      },
    ),
    GoRoute(
      name: RouteNames.authName,
      path: '/auth/name',
      builder: (context, state) => const NameEntryView(),
    ),
    GoRoute(
      name: RouteNames.authCongratulations,
      path: '/auth/congratulations',
      builder: (context, state) => const CongratulationsView(),
    ),
    GoRoute(
      name: RouteNames.dashboard,
      path: '/dashboard',
      builder: (context, state) => const HomeView(),
    ),
    GoRoute(
      name: RouteNames.profile,
      path: '/profile',
      builder: (context, state) => const ProfileView(),
    ),
    GoRoute(
      name: RouteNames.notifications,
      path: '/notifications',
      builder: (context, state) => const NotificationsView(),
    ),
    GoRoute(
      name: RouteNames.categoryDetail,
      path: '/category/:categoryId',
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId'] ?? 'cricket';
        return CategoryDetailView(categoryId: categoryId);
      },
    ),
    GoRoute(
      name: RouteNames.gameDetails,
      path: '/game-details',
      pageBuilder: (context, state) {
        final game = state.extra as GameModel?;
        if (game == null) {
          return MaterialPage(
            key: state.pageKey,
            child: FileNotFound(message: 'Game data not found'),
          );
        }
        return CustomTransitionPage(
          key: state.pageKey,
          child: GameView(game: game),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                child: child,
              ),
            );
          },
        );
      },
    ),
  ];

  Widget Function(BuildContext, GoRouterState) get errorBuilder =>
      (context, state) => FileNotFound(message: '${state.error?.message}');
}
