// ignore_for_file: deprecated_member_use
import 'dart:ui';
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/storage_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  Widget build(BuildContext context) {
    final stats = StorageService.subjectWiseStats();
    final subjectNames = stats.keys.toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text('Statistics', style: AppTheme.sectionHeader().copyWith(fontSize: 28)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Text(
                'Tap numbers to edit • Tap subject to mark cancelled',
                style: AppTheme.cardSubtitle(),
              ),
            ),

            // Table header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.05),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Subject',
                        style: AppTheme.cardSubtitle().copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Total',
                        style: AppTheme.cardSubtitle().copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Attended',
                        style: AppTheme.cardSubtitle().copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 40), // space for percentage
                  ],
                ),
              ),
            ),

            // Table rows
            Expanded(
              child: subjectNames.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bar_chart_rounded,
                              size: 48,
                              color: AppTheme.textMuted.withOpacity(0.3)),
                          const SizedBox(height: 12),
                          Text('No data yet', style: AppTheme.cardSubtitle()),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: subjectNames.length,
                      itemBuilder: (context, index) {
                        final name = subjectNames[index];
                        final data = stats[name]!;
                        final total = data['total']!;
                        final attended = data['attended']!;
                        final pct = total > 0
                            ? (attended / total * 100)
                            : 100.0;
                        final isGood = pct >= 75;

                        return Container(
                          decoration: BoxDecoration(
                            color: index.isEven
                                ? AppTheme.surfaceLight.withOpacity(0.5)
                                : Colors.transparent,
                            borderRadius: index == subjectNames.length - 1
                                ? const BorderRadius.vertical(
                                    bottom: Radius.circular(28))
                                : null,
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          child: Row(
                            children: [
                              // Subject name (tappable for cancellation)
                              Expanded(
                                flex: 3,
                                child: GestureDetector(
                                  onTap: () => _showCancelDialog(context, name),
                                  child: Text(
                                    name,
                                    style: AppTheme.cardTitle().copyWith(
                                      fontSize: 15,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          AppTheme.textMuted.withOpacity(0.3),
                                      decorationStyle:
                                          TextDecorationStyle.dotted,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              // Total TextField
                              Expanded(
                                flex: 2,
                                child: _EditableNumber(
                                  value: total,
                                  onChanged: (val) async {
                                    await StorageService.updateSubjectCounts(
                                        name, val, attended);
                                    setState(() {});
                                  },
                                ),
                              ),
                              // Attended TextField
                              Expanded(
                                flex: 2,
                                child: _EditableNumber(
                                  value: attended,
                                  onChanged: (val) async {
                                    await StorageService.updateSubjectCounts(
                                        name, total, val);
                                    setState(() {});
                                  },
                                ),
                              ),
                              // Percentage badge
                              SizedBox(
                                width: 40,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isGood
                                        ? AppTheme.attended.withOpacity(0.1)
                                        : AppTheme.missed.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${pct.toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isGood
                                          ? AppTheme.attended
                                          : AppTheme.missed,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            // Reset Semester button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showResetDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.missed.withOpacity(0.1),
                    foregroundColor: AppTheme.missed,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppTheme.borderRadius,
                    ),
                  ),
                  child: Text(
                    'Reset Semester',
                    style: AppTheme.bodyText().copyWith(
                      color: AppTheme.missed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, String subjectName) {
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
                          style: AppTheme.sectionHeader().copyWith(fontSize: 18)),
                      const SizedBox(height: 8),
                      Text(subjectName, style: AppTheme.cardSubtitle()),
                      const SizedBox(height: 20),
                      // Date picker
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
                                setState(() {});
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

  void _showResetDialog(BuildContext context) {
    // First confirmation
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
            child: Container(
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
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.missed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.warning_amber_rounded,
                        color: AppTheme.missed, size: 28),
                  ),
                  const SizedBox(height: 20),
                  Text('Reset Semester?',
                      style: AppTheme.sectionHeader().copyWith(fontSize: 20)),
                  const SizedBox(height: 12),
                  Text(
                    'This will permanently delete all your subjects, attendance records, and settings.',
                    style: AppTheme.cardSubtitle(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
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
                          onPressed: () {
                            Navigator.pop(context);
                            _showSecondConfirmation(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.missed,
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSecondConfirmation(BuildContext context) {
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
            child: Container(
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
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.missed.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.delete_forever,
                        color: AppTheme.missed, size: 28),
                  ),
                  const SizedBox(height: 20),
                  Text('Are you absolutely sure?',
                      style: AppTheme.sectionHeader().copyWith(fontSize: 18)),
                  const SizedBox(height: 12),
                  Text(
                    'This action cannot be undone. All data will be lost.',
                    style: AppTheme.cardSubtitle(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppTheme.borderRadius,
                            ),
                            backgroundColor: AppTheme.surfaceLight,
                          ),
                          child: Text('Keep Data',
                              style: AppTheme.bodyText()
                                  .copyWith(color: AppTheme.textMuted)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await StorageService.resetSemester();
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                            setState(() {});
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.missed,
                          ),
                          child: const Text('Delete All'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Editable Number Widget ─────────────────────────────────
class _EditableNumber extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _EditableNumber({
    required this.value,
    required this.onChanged,
  });

  @override
  State<_EditableNumber> createState() => _EditableNumberState();
}

class _EditableNumberState extends State<_EditableNumber> {
  late TextEditingController _controller;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(_EditableNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing) {
      _controller.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _isEditing = true);
      },
      child: _isEditing
          ? SizedBox(
              height: 40,
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                autofocus: true,
                style: AppTheme.bodyText().copyWith(fontSize: 15),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 8),
                  filled: true,
                  fillColor: AppTheme.secondary.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (value) {
                  final parsed = int.tryParse(value);
                  if (parsed != null && parsed >= 0) {
                    widget.onChanged(parsed);
                  }
                  setState(() => _isEditing = false);
                },
                onTapOutside: (_) {
                  final parsed = int.tryParse(_controller.text);
                  if (parsed != null && parsed >= 0) {
                    widget.onChanged(parsed);
                  }
                  setState(() => _isEditing = false);
                },
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text(
                widget.value.toString(),
                style: AppTheme.bodyText().copyWith(fontSize: 15),
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}
