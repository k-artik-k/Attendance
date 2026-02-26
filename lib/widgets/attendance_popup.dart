// ignore_for_file: deprecated_member_use
import 'dart:ui';
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/storage_service.dart';

class AttendancePopup extends StatelessWidget {
  final String subjectName;
  final String roomNumber;
  final String time;
  final bool showCancelOption;
  final VoidCallback? onCancelled;

  const AttendancePopup({
    super.key,
    required this.subjectName,
    required this.roomNumber,
    required this.time,
    this.showCancelOption = false,
    this.onCancelled,
  });

  static Future<void> show(
    BuildContext context, {
    required String subjectName,
    required String roomNumber,
    required String time,
    bool showCancelOption = false,
    VoidCallback? onCancelled,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: AppTheme.animDuration,
      transitionBuilder: (context, anim, secondAnim, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 6 * anim.value,
            sigmaY: 6 * anim.value,
          ),
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: anim,
              curve: Curves.easeOut,
            ),
            child: ScaleTransition(
              scale: CurvedAnimation(
                parent: anim,
                curve: Curves.easeOutBack,
              ),
              child: child,
            ),
          ),
        );
      },
      pageBuilder: (context, anim, secondAnim) {
        return Center(
          child: AttendancePopup(
            subjectName: subjectName,
            roomNumber: roomNumber,
            time: time,
            showCancelOption: showCancelOption,
            onCancelled: onCancelled,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppTheme.borderRadius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 40,
              spreadRadius: 0,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.class_outlined,
                color: AppTheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              subjectName,
              style: AppTheme.sectionHeader(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildInfoRow(Icons.room_outlined, 'Room', roomNumber),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.schedule, 'Time', time),
            const SizedBox(height: 28),
            // Cancel Class button (shown on long-press)
            if (showCancelOption) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showCancelDatePicker(context);
                  },
                  icon: const Icon(Icons.event_busy, size: 18),
                  label: const Text('Cancel Class'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.missed.withOpacity(0.1),
                    foregroundColor: AppTheme.missed,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppTheme.borderRadius,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTheme.borderRadius,
                  ),
                  backgroundColor: AppTheme.surfaceLight,
                ),
                child: Text(
                  'Dismiss',
                  style: AppTheme.bodyText().copyWith(
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDatePicker(BuildContext context) {
    DateTime selectedDate = DateTime.now();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: AppTheme.animDuration,
      transitionBuilder: (context, anim, secondAnim, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 6 * anim.value,
            sigmaY: 6 * anim.value,
          ),
          child: FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
            child: ScaleTransition(
              scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
              child: child,
            ),
          ),
        );
      },
      pageBuilder: (context, anim, secondAnim) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppTheme.borderRadius,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.secondary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.event_busy,
                            color: AppTheme.primary, size: 24),
                      ),
                      const SizedBox(height: 16),
                      Text('Mark Class Cancelled',
                          style:
                              AppTheme.sectionHeader().copyWith(fontSize: 18)),
                      const SizedBox(height: 8),
                      Text(subjectName, style: AppTheme.cardSubtitle()),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime.now(),
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.light().copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: AppTheme.primary,
                                    secondary: AppTheme.secondary,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: AppTheme.borderRadius,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 18, color: AppTheme.textMuted),
                              const SizedBox(width: 10),
                              Text(
                                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                                style: AppTheme.bodyText(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppTheme.borderRadius,
                                ),
                                backgroundColor: AppTheme.surfaceLight,
                              ),
                              child: Text('Cancel',
                                  style: AppTheme.bodyText()
                                      .copyWith(color: AppTheme.textMuted)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                await StorageService.markCancelled(
                                    subjectName, selectedDate);
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                                onCancelled?.call();
                              },
                              child: const Text('Confirm'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textMuted, size: 20),
        const SizedBox(width: 12),
        Text(label, style: AppTheme.cardSubtitle()),
        const Spacer(),
        Text(
          value,
          style: AppTheme.bodyText().copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
