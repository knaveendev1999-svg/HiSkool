import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student_model.dart';
import '../providers/attendance_provider.dart';

/// Admin-only screen listing absent students (defaulters) for follow-up.
class DefaultersReportScreen extends StatelessWidget {
  const DefaultersReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Defaulters Report'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Selector<AttendanceProvider, List<StudentModel>>(
                selector: (_, AttendanceProvider p) => p.absentStudents,
                builder: (
                  BuildContext context,
                  List<StudentModel> defaulters,
                  _,
                ) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 30,
                              color: colorScheme.onTertiaryContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'School Admin • Defaulters Overview',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onTertiaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${defaulters.length} absent student${defaulters.length == 1 ? '' : 's'} requiring guardian follow-up.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onTertiaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: defaulters.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 56,
                                      color: Color(0xFF1B873F),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No Defaulters Today!',
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'All students are currently marked Present.',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                itemCount: defaulters.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (BuildContext context, int index) {
                                  final StudentModel student = defaulters[index];
                                  final String? phone =
                                      student.guardianPhone?.trim();
                                  final bool hasPhone =
                                      phone != null && phone.isNotEmpty;

                                  return Card(
                                    elevation: 0,
                                    margin: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: BorderSide(
                                        color: colorScheme.error
                                            .withOpacity(0.35),
                                      ),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            colorScheme.error.withOpacity(0.12),
                                        child: Text(
                                          student.rollNo.toString(),
                                          style: TextStyle(
                                            color: colorScheme.error,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        student.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        hasPhone
                                            ? 'Guardian: $phone'
                                            : 'Guardian: Phone Not Updated',
                                      ),
                                      trailing: Chip(
                                        label: const Text('Absent'),
                                        backgroundColor:
                                            colorScheme.error.withOpacity(0.12),
                                        labelStyle: TextStyle(
                                          color: colorScheme.error,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        side: BorderSide.none,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
