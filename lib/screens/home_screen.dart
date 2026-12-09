import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_provider.dart';
import '../providers/role_provider.dart';
import '../routes/app_router.dart';
import '../widgets/attendance_summary.dart';

/// Main dashboard screen for HiSkool with Role Switcher and module navigation.
class HomeScreen extends StatefulWidget {
  final String? accessDeniedToken;

  const HomeScreen({
    super.key,
    this.accessDeniedToken,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.accessDeniedToken != null) {
      _showAccessDeniedSnackBar();
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.accessDeniedToken != null &&
        widget.accessDeniedToken != oldWidget.accessDeniedToken) {
      _showAccessDeniedSnackBar();
    }
  }

  void _showAccessDeniedSnackBar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Access Denied: Admin Privileges Required',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final UserRole currentRole = context.watch<RoleProvider>().currentRole;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HiSkool',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _RoleSwitcherButton(
              currentRole: currentRole,
              onRoleSelected: (UserRole role) {
                context.read<RoleProvider>().setRole(role);
              },
            ),
          ),
        ],
      ),
      drawer: _AppDrawer(currentRole: currentRole),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WelcomeBanner(currentRole: currentRole),
                  const SizedBox(height: 20),
                  Text(
                    'Today\'s Attendance Snapshot',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Selector<AttendanceProvider,
                      ({int total, int present, int absent})>(
                    selector: (_, AttendanceProvider provider) => (
                      total: provider.totalStudents,
                      present: provider.presentCount,
                      absent: provider.absentCount,
                    ),
                    builder: (_, data, __) {
                      return AttendanceSummary(
                        totalStudents: data.total,
                        presentCount: data.present,
                        absentCount: data.absent,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Quick Actions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final bool isWide = constraints.maxWidth >= 600;
                      final List<Widget> actionCards = [
                        _DashboardActionCard(
                          title: 'Teacher Attendance',
                          subtitle:
                              'Mark Present/Absent, search students, save offline & sync.',
                          icon: Icons.fact_check_rounded,
                          accentColor: colorScheme.primary,
                          buttonLabel: 'Open Attendance',
                          onPressed: () =>
                              context.push(AppRouter.attendancePath),
                        ),
                        _DashboardActionCard(
                          title: 'School Notices',
                          subtitle:
                              'View latest school circulars and announcements via REST API.',
                          icon: Icons.campaign_rounded,
                          accentColor: const Color(0xFF0E7490),
                          buttonLabel: 'View Notices',
                          onPressed: () => context.push(AppRouter.noticesPath),
                        ),
                        _DashboardActionCard(
                          title: 'Defaulters Report',
                          subtitle: currentRole == UserRole.schoolAdmin
                              ? 'Admin access granted. Review absent students.'
                              : 'Restricted to School Admin role.',
                          icon: Icons.admin_panel_settings_rounded,
                          accentColor: const Color(0xFFB45309),
                          buttonLabel: 'See Defaulters Report',
                          onPressed: () =>
                              context.go(AppRouter.defaultersPath),
                        ),
                      ];

                      if (!isWide) {
                        return Column(
                          children: [
                            for (int i = 0; i < actionCards.length; i++) ...[
                              actionCards[i],
                              if (i < actionCards.length - 1)
                                const SizedBox(height: 12),
                            ],
                          ],
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: actionCards.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              constraints.maxWidth >= 960 ? 3 : 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 210,
                        ),
                        itemBuilder: (_, int index) => actionCards[index],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSwitcherButton extends StatelessWidget {
  final UserRole currentRole;
  final ValueChanged<UserRole> onRoleSelected;

  const _RoleSwitcherButton({
    required this.currentRole,
    required this.onRoleSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isAdmin = currentRole == UserRole.schoolAdmin;

    return PopupMenuButton<UserRole>(
      tooltip: 'Switch Application Role',
      initialValue: currentRole,
      onSelected: onRoleSelected,
      itemBuilder: (BuildContext context) => <PopupMenuEntry<UserRole>>[
        const PopupMenuItem<UserRole>(
          value: UserRole.teacher,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.school_outlined),
            title: Text('Teacher'),
          ),
        ),
        const PopupMenuItem<UserRole>(
          value: UserRole.schoolAdmin,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.admin_panel_settings_outlined),
            title: Text('School Admin'),
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isAdmin
              ? colorScheme.tertiaryContainer
              : colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isAdmin
                  ? Icons.admin_panel_settings_rounded
                  : Icons.school_rounded,
              size: 18,
              color: isAdmin
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 6),
            Text(
              currentRole.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isAdmin
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: isAdmin
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final UserRole currentRole;

  const _WelcomeBanner({required this.currentRole});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isAdmin = currentRole == UserRole.schoolAdmin;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.primary.withOpacity(0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'HiSkool Attendance Portal',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isAdmin
                ? 'Signed in as School Admin — Full access including Defaulters Report.'
                : 'Signed in as Teacher — Manage daily attendance and view notices.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.92),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _DashboardActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accentColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: onPressed,
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final UserRole currentRole;

  const _AppDrawer({required this.currentRole});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.school_rounded,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HiSkool',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Role: ${currentRole.label}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                context.go(AppRouter.homePath);
              },
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: const Text('Teacher Attendance'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRouter.attendancePath);
              },
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: const Text('School Notices'),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRouter.noticesPath);
              },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('See Defaulters Report'),
              onTap: () {
                Navigator.pop(context);
                context.go(AppRouter.defaultersPath);
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Switch Role',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<UserRole>(
                      segments: const [
                        ButtonSegment<UserRole>(
                          value: UserRole.teacher,
                          label: Text('Teacher'),
                        ),
                        ButtonSegment<UserRole>(
                          value: UserRole.schoolAdmin,
                          label: Text('Admin'),
                        ),
                      ],
                      selected: {currentRole},
                      onSelectionChanged: (Set<UserRole> selection) {
                        context.read<RoleProvider>().setRole(selection.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
