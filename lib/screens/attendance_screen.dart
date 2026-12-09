import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student_model.dart';
import '../providers/attendance_provider.dart';
import '../widgets/attendance_summary.dart';
import '../widgets/student_card.dart';

/// Responsive Teacher Attendance Screen with real-time search, Provider state,
/// offline persistence, and absent-student JSON sync.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final String existingQuery =
        context.read<AttendanceProvider>().searchQuery;
    _searchController = TextEditingController(text: existingQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveOffline() async {
    final AttendanceProvider provider = context.read<AttendanceProvider>();
    final bool saved = await provider.saveAttendanceOffline();
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Attendance saved offline successfully (${provider.totalStudents} students).'
                : 'Failed to save attendance offline. Please try again.',
          ),
          backgroundColor: saved
              ? const Color(0xFF1B873F)
              : Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleSyncToServer() {
    final AttendanceProvider provider = context.read<AttendanceProvider>();
    final int absentCount = provider.syncAbsentStudentsToConsole();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Synced $absentCount absent student${absentCount == 1 ? '' : 's'} in server payload.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Attendance'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: (String value) {
                      context.read<AttendanceProvider>().setSearchQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by student name or roll number...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (_, TextEditingValue value, __) {
                          if (value.text.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<AttendanceProvider>()
                                  .setSearchQuery('');
                            },
                          );
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLowest,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Selector<AttendanceProvider, bool>(
                          selector: (_, AttendanceProvider p) => p.isSaving,
                          builder: (_, bool isSaving, __) {
                            return OutlinedButton.icon(
                              onPressed: isSaving ? null : _handleSaveOffline,
                              icon: isSaving
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_alt_rounded),
                              label: const Text('Save Offline'),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _handleSyncToServer,
                          icon: const Icon(Icons.cloud_upload_rounded),
                          label: const Text('Sync to Server'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Selector<AttendanceProvider, List<StudentModel>>(
                      selector: (_, AttendanceProvider p) =>
                          p.filteredStudents,
                      shouldRebuild: (
                        List<StudentModel> prev,
                        List<StudentModel> next,
                      ) =>
                          !listEquals(prev, next),
                      builder: (
                        BuildContext context,
                        List<StudentModel> students,
                        _,
                      ) {
                        if (students.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 48,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No matching students found.',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            final bool isTabletOrDesktop =
                                constraints.maxWidth >= 600;

                            if (!isTabletOrDesktop) {
                              return ListView.separated(
                                itemCount: students.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (BuildContext context, int index) {
                                  final StudentModel student = students[index];
                                  return StudentCard(
                                    student: student,
                                    onAttendanceChanged: (_) {
                                      context
                                          .read<AttendanceProvider>()
                                          .toggleAttendance(student.id);
                                    },
                                  );
                                },
                              );
                            }

                            final int crossAxisCount =
                                constraints.maxWidth >= 1000 ? 3 : 2;

                            return GridView.builder(
                              itemCount: students.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent: 168,
                                ),
                              itemBuilder: (BuildContext context, int index) {
                                final StudentModel student = students[index];
                                return StudentCard(
                                  student: student,
                                  onAttendanceChanged: (_) {
                                    context
                                        .read<AttendanceProvider>()
                                        .toggleAttendance(student.id);
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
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
