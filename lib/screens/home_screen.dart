// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/storage_service.dart';
import '../widgets/subject_card.dart';
import '../widgets/breakdown_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _heroController;
  late Animation<double> _heroAnimation;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _heroAnimation = CurvedAnimation(
      parent: _heroController,
      curve: Curves.easeOutCubic,
    );
    _heroController.forward();
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todaySubjects = StorageService.getSubjectsForDay(now.weekday);
    final percentage = StorageService.overallPercentage();
    final totalAttended = StorageService.totalAttended();
    final totalClasses = StorageService.totalClasses();
    final missed = totalClasses - totalAttended;
    final skips = StorageService.overallSkips();
    final isAbove = StorageService.isAboveTarget();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // ─── Hero Section (top ~40%) ────────────────────────
          Expanded(
            flex: 40,
            child: SafeArea(
              bottom: false,
              child: GestureDetector(
                onLongPress: () {
                  BreakdownSheet.show(context).then((_) => _refresh());
                },
                child: AnimatedBuilder(
                  animation: _heroAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _heroAnimation.value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - _heroAnimation.value)),
                        child: child,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Spacer(flex: 1),
                        // Percentage
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              percentage.toStringAsFixed(0),
                              style: AppTheme.heroPercentage(),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16, left: 4),
                              child: Text(
                                '%',
                                style: AppTheme.heroPercentage().copyWith(
                                  fontSize: 36,
                                  color: AppTheme.primary.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Overall Attendance',
                          style: AppTheme.heroSubtext(),
                        ),
                        const SizedBox(height: 20),
                        // Progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: SizedBox(
                            height: 10,
                            width: double.infinity,
                            child: totalClasses == 0
                                ? Container(
                                    color: AppTheme.surfaceLight,
                                  )
                                : Row(
                                    children: [
                                      if (totalAttended > 0)
                                        Expanded(
                                          flex: totalAttended,
                                          child: Container(
                                            color: AppTheme.attended,
                                          ),
                                        ),
                                      if (missed > 0)
                                        Expanded(
                                          flex: missed,
                                          child: Container(
                                            color: AppTheme.missed,
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Legend
                        Row(
                          children: [
                            _legendDot(AppTheme.attended, 'Attended ($totalAttended)'),
                            const SizedBox(width: 16),
                            _legendDot(AppTheme.missed, 'Missed ($missed)'),
                          ],
                        ),
                        const Spacer(flex: 1),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ─── Timetable (middle ~50%) ───────────────────────
          Expanded(
            flex: 50,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Today's Classes", style: AppTheme.sectionHeader()),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _dayName(now.weekday),
                            style: AppTheme.cardSubtitle().copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: todaySubjects.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_available,
                                  size: 48,
                                  color: AppTheme.textMuted.withOpacity(0.3),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No classes today!',
                                  style: AppTheme.cardSubtitle(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Go to Setup to add your schedule',
                                  style: AppTheme.cardSubtitle().copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: todaySubjects.length,
                            itemBuilder: (context, index) {
                              final subject = todaySubjects[index];
                              final record =
                                  StorageService.getTodayRecord(subject.name);
                              return SubjectCard(
                                subjectName: subject.name,
                                roomNumber: subject.roomNumber,
                                time: subject.time,
                                currentStatus: record?.status,
                                onStatusChanged: (status) async {
                                  await StorageService.markAttendance(
                                    subject.name,
                                    status,
                                  );
                                  _refresh();
                                },
                                onCancelled: () => _refresh(),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Footer (bottom ~10%) ──────────────────────────
          AnimatedContainer(
            duration: AppTheme.animDuration,
            curve: AppTheme.animCurve,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Text(
                totalClasses == 0
                    ? 'ADD SUBJECTS TO GET STARTED'
                    : isAbove
                        ? 'YOU CAN SKIP $skips CLASSES MORE'
                        : 'ATTEND $skips MORE CLASSES TO RECOVER',
                style: AppTheme.footerText(),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTheme.cardSubtitle().copyWith(fontSize: 12)),
      ],
    );
  }

  String _dayName(int weekday) {
    const days = [
      '',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return days[weekday];
  }
}
