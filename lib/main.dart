import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/attendance_provider.dart';
import 'providers/notice_provider.dart';
import 'providers/role_provider.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AttendanceProvider attendanceProvider = AttendanceProvider();
  await attendanceProvider.initialize();

  final RoleProvider roleProvider = RoleProvider();
  final AppRouter appRouter = AppRouter(roleProvider: roleProvider);

  runApp(
    HiSkoolApp(
      attendanceProvider: attendanceProvider,
      roleProvider: roleProvider,
      appRouter: appRouter,
    ),
  );
}

/// Root widget for the HiSkool – Teacher Attendance Management System.
class HiSkoolApp extends StatelessWidget {
  final AttendanceProvider attendanceProvider;
  final RoleProvider roleProvider;
  final AppRouter appRouter;

  const HiSkoolApp({
    super.key,
    required this.attendanceProvider,
    required this.roleProvider,
    required this.appRouter,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AttendanceProvider>.value(
          value: attendanceProvider,
        ),
        ChangeNotifierProvider<RoleProvider>.value(
          value: roleProvider,
        ),
        ChangeNotifierProvider<NoticeProvider>(
          create: (_) => NoticeProvider(),
        ),
      ],
      child: MaterialApp.router(
        title: 'HiSkool – Teacher Attendance Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E40AF),
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
          ),
        ),
        routerConfig: appRouter.router,
      ),
    );
  }
}
