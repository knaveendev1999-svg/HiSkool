import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/role_provider.dart';
import '../screens/attendance_screen.dart';
import '../screens/defaulters_screen.dart';
import '../screens/home_screen.dart';
import '../screens/notices_screen.dart';

/// Centralized GoRouter configuration with role-based route protection.
class AppRouter {
  static const String homePath = '/';
  static const String attendancePath = '/attendance';
  static const String noticesPath = '/notices';
  static const String defaultersPath = '/defaulters';

  final RoleProvider roleProvider;
  late final GoRouter router;

  AppRouter({required this.roleProvider}) {
    router = GoRouter(
      initialLocation: homePath,
      refreshListenable: roleProvider,
      redirect: (BuildContext context, GoRouterState state) {
        final bool goingToDefaulters = state.matchedLocation == defaultersPath;
        if (goingToDefaulters && !roleProvider.isAdmin) {
          final String token = DateTime.now().microsecondsSinceEpoch.toString();
          return '$homePath?denied=$token';
        }
        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: homePath,
          name: 'home',
          builder: (BuildContext context, GoRouterState state) {
            final String? deniedToken = state.uri.queryParameters['denied'];
            return HomeScreen(accessDeniedToken: deniedToken);
          },
        ),
        GoRoute(
          path: attendancePath,
          name: 'attendance',
          builder: (BuildContext context, GoRouterState state) {
            return const AttendanceScreen();
          },
        ),
        GoRoute(
          path: noticesPath,
          name: 'notices',
          builder: (BuildContext context, GoRouterState state) {
            return const NoticesScreen();
          },
        ),
        GoRoute(
          path: defaultersPath,
          name: 'defaulters',
          builder: (BuildContext context, GoRouterState state) {
            return const DefaultersReportScreen();
          },
        ),
      ],
    );
  }
}
