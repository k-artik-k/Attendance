// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/attendance_popup.dart';

class SubjectCard extends StatelessWidget {
  final String subjectName;
  final String roomNumber;
  final String time;
  final String? currentStatus; // 'P', 'A', or null
  final ValueChanged<String> onStatusChanged;
  final VoidCallback? onCancelled;

  const SubjectCard({
    super.key,
    required this.subjectName,
    required this.roomNumber,
    required this.time,
    this.currentStatus,
    required this.onStatusChanged,
    this.onCancelled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AttendancePopup.show(
        context,
        subjectName: subjectName,
        roomNumber: roomNumber,
        time: time,
      ),
      onLongPress: () => AttendancePopup.show(
        context,
        subjectName: subjectName,
        roomNumber: roomNumber,
        time: time,
        showCancelOption: true,
        onCancelled: onCancelled,
      ),
      child: AnimatedContainer(
        duration: AppTheme.animDuration,
        curve: AppTheme.animCurve,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: currentStatus == 'P'
              ? AppTheme.attended.withOpacity(0.05)
              : currentStatus == 'A'
                  ? AppTheme.missed.withOpacity(0.05)
                  : AppTheme.cardBg,
          borderRadius: AppTheme.borderRadius,
          border: Border.all(
            color: currentStatus == 'P'
                ? AppTheme.attended.withOpacity(0.2)
                : currentStatus == 'A'
                    ? AppTheme.missed.withOpacity(0.2)
                    : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Subject info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subjectName, style: AppTheme.cardTitle()),
                  const SizedBox(height: 4),
                  Text(
                    '$time  •  $roomNumber',
                    style: AppTheme.cardSubtitle(),
                  ),
                ],
              ),
            ),
            // Toggle buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildToggle(
                  context,
                  label: 'P',
                  isActive: currentStatus == 'P',
                  activeColor: AppTheme.attended,
                  onTap: () => onStatusChanged('P'),
                ),
                const SizedBox(width: 8),
                _buildToggle(
                  context,
                  label: 'A',
                  isActive: currentStatus == 'A',
                  activeColor: AppTheme.missed,
                  onTap: () => onStatusChanged('A'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle(
    BuildContext context, {
    required String label,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.animDuration,
        curve: AppTheme.animCurve,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive ? activeColor : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.bodyText().copyWith(
              color: isActive ? Colors.white : AppTheme.textMuted,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
