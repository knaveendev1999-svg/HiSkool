import 'package:flutter/material.dart';

/// Displays live Total, Present, and Absent student counts.
class AttendanceSummary extends StatelessWidget {
  final int totalStudents;
  final int presentCount;
  final int absentCount;

  const AttendanceSummary({
    super.key,
    required this.totalStudents,
    required this.presentCount,
    required this.absentCount,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: _SummaryMetricTile(
            label: 'Total',
            count: totalStudents,
            icon: Icons.groups_rounded,
            accentColor: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryMetricTile(
            label: 'Present',
            count: presentCount,
            icon: Icons.check_circle_rounded,
            accentColor: const Color(0xFF1B873F),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryMetricTile(
            label: 'Absent',
            count: absentCount,
            icon: Icons.cancel_rounded,
            accentColor: colorScheme.error,
          ),
        ),
      ],
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color accentColor;

  const _SummaryMetricTile({
    required this.label,
    required this.count,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            count.toString(),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
