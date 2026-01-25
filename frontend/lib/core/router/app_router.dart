import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/investors/presentation/pages/investor_detail_page.dart';
import '../../features/companies/presentation/pages/company_detail_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/landing/presentation/pages/pricing_page.dart';
import '../widgets/main_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';
      final isPublicRoute = state.matchedLocation == '/' ||
          state.matchedLocation == '/pricing';

      // If user is not authenticated and trying to access protected route
      if (!isAuthenticated && !isAuthRoute && !isPublicRoute) {
        return '/login';
      }

      // If user is authenticated and trying to access auth routes
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      // Public routes
      GoRoute(
        path: '/',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/pricing',
        builder: (context, state) => const PricingPage(),
      ),

      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // App shell with navigation (minimalist: only Home and Settings)
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          // Home - primary destination
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          // Investor detail page (singular URL)
          GoRoute(
            path: '/investor/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return InvestorDetailPage(investorId: id);
            },
          ),
          // Company detail page
          GoRoute(
            path: '/companies/:ticker',
            builder: (context, state) {
              final ticker = state.pathParameters['ticker']!;
              final investorId = state.uri.queryParameters['investor'];
              return CompanyDetailPage(
                ticker: ticker,
                investorId: investorId,
              );
            },
          ),
          // Settings
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});
