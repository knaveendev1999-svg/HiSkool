import 'package:flutter/material.dart';

import '../models/student_model.dart';

/// Reusable card displaying a student's details, guardian phone, and
/// Present/Absent attendance toggle.
class StudentCard extends StatelessWidget {
  final StudentModel student;
  final ValueChanged<bool> onAttendanceChanged;

  const StudentCard({
    super.key,
    required this.student,
    required this.onAttendanceChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isPresent = student.isPresent;

    final Color statusColor =
        isPresent ? const Color(0xFF1B873F) : colorScheme.error;
    final Color statusBg = isPresent
        ? const Color(0xFF1B873F).withOpacity(0.10)
        : colorScheme.error.withOpacity(0.10);

    final String? phone = student.guardianPhone?.trim();
    final bool hasPhone = phone != null && phone.isNotEmpty;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isPresent
              ? colorScheme.outlineVariant
              : colorScheme.error.withOpacity(0.45),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: statusBg,
                  child: Text(
                    student.name.isNotEmpty
                        ? student.name[0].toUpperCase()
                        : '?',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Roll No: ${student.rollNo}  •  ${student.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPresent ? 'Present' : 'Absent',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  hasPhone
                      ? Icons.phone_outlined
                      : Icons.phone_disabled_outlined,
                  size: 18,
                  color: hasPhone
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasPhone ? phone : 'Phone Not Updated',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: hasPhone
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant,
                      fontStyle: hasPhone ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: isPresent,
                  onChanged: onAttendanceChanged,
                  activeColor: const Color(0xFF1B873F),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
