// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/subject.dart';
import '../services/storage_service.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  @override
  Widget build(BuildContext context) {
    final subjects = StorageService.getAllSubjects();

    // Group by day
    final grouped = <int, List<Subject>>{};
    for (final s in subjects) {
      grouped.putIfAbsent(s.dayOfWeek, () => []).add(s);
    }
    for (final list in grouped.values) {
      list.sort((a, b) => a.time.compareTo(b.time));
    }

    final days = grouped.keys.toList()..sort();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
              child: Text('Schedule',
                  style: AppTheme.sectionHeader().copyWith(fontSize: 28)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Text(
                'Set up your weekly timetable',
                style: AppTheme.cardSubtitle(),
              ),
            ),

            // Subject list grouped by day
            Expanded(
              child: subjects.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_month_outlined,
                              size: 56,
                              color: AppTheme.textMuted.withOpacity(0.3)),
                          const SizedBox(height: 16),
                          Text('No subjects yet', style: AppTheme.cardSubtitle()),
                          const SizedBox(height: 8),
                          Text(
                            'Tap + to add your first class',
                            style: AppTheme.cardSubtitle()
                                .copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: days.length,
                      itemBuilder: (context, dayIndex) {
                        final day = days[dayIndex];
                        final daySubjects = grouped[day]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 16, bottom: 10),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _dayName(day),
                                      style: AppTheme.cardSubtitle().copyWith(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...daySubjects.map((subject) => _buildSubjectTile(
                                  context, subject)),
                          ],
                        );
                      },
                    ),
            ),

            // Add button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddEditDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Subject'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectTile(BuildContext context, Subject subject) {
    return Dismissible(
      key: ValueKey(subject.key),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppTheme.missed.withOpacity(0.1),
          borderRadius: AppTheme.borderRadius,
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.missed),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: AppTheme.borderRadius),
            title: Text('Delete ${subject.name}?', style: AppTheme.cardTitle()),
            content: Text(
              'This will remove this class from your schedule.',
              style: AppTheme.cardSubtitle(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.missed,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) async {
        await StorageService.deleteSubject(subject);
        setState(() {});
      },
      child: GestureDetector(
        onTap: () => _showAddEditDialog(context, subject: subject),
        child: AnimatedContainer(
          duration: AppTheme.animDuration,
          curve: AppTheme.animCurve,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: AppTheme.borderRadius,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    subject.name.isNotEmpty
                        ? subject.name[0].toUpperCase()
                        : '?',
                    style: AppTheme.cardTitle().copyWith(
                      color: AppTheme.primary,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subject.name, style: AppTheme.cardTitle()),
                    const SizedBox(height: 3),
                    Text(
                      '${subject.time}  •  Room ${subject.roomNumber}',
                      style: AppTheme.cardSubtitle(),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: AppTheme.textMuted.withOpacity(0.4)),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, {Subject? subject}) {
    final nameController =
        TextEditingController(text: subject?.name ?? '');
    final roomController =
        TextEditingController(text: subject?.roomNumber ?? '');
    TimeOfDay selectedTime = subject != null
        ? TimeOfDay(
            hour: int.tryParse(subject.time.split(':')[0]) ?? 9,
            minute: int.tryParse(subject.time.split(':')[1]) ?? 0,
          )
        : const TimeOfDay(hour: 9, minute: 0);
    int selectedDay = subject?.dayOfWeek ?? DateTime.now().weekday;
    final isEditing = subject != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.textMuted.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        isEditing ? 'Edit Subject' : 'Add Subject',
                        style: AppTheme.sectionHeader(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Subject Name
                    Text('Subject Name', style: AppTheme.cardSubtitle()),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      style: AppTheme.bodyText(),
                      decoration: InputDecoration(
                        hintText: 'e.g. Mathematics',
                        hintStyle: AppTheme.cardSubtitle(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Room Number
                    Text('Room Number', style: AppTheme.cardSubtitle()),
                    const SizedBox(height: 8),
                    TextField(
                      controller: roomController,
                      style: AppTheme.bodyText(),
                      decoration: InputDecoration(
                        hintText: 'e.g. A-101',
                        hintStyle: AppTheme.cardSubtitle(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Time picker
                    Text('Time', style: AppTheme.cardSubtitle()),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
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
                          setSheetState(() => selectedTime = picked);
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: AppTheme.borderRadius,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.schedule,
                                size: 18, color: AppTheme.textMuted),
                            const SizedBox(width: 10),
                            Text(
                              '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                              style: AppTheme.bodyText(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Day of week
                    Text('Day of Week', style: AppTheme.cardSubtitle()),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: List.generate(7, (index) {
                        final day = index + 1;
                        final isSelected = selectedDay == day;
                        return GestureDetector(
                          onTap: () {
                            setSheetState(() => selectedDay = day);
                          },
                          child: AnimatedContainer(
                            duration: AppTheme.animDuration,
                            curve: AppTheme.animCurve,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              _shortDayName(day),
                              style: AppTheme.cardSubtitle().copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 28),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final name = nameController.text.trim();
                          final room = roomController.text.trim();
                          if (name.isEmpty || room.isEmpty) return;

                          final timeStr =
                              '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';

                          if (isEditing) {
                            subject!.name = name;
                            subject.roomNumber = room;
                            subject.time = timeStr;
                            subject.dayOfWeek = selectedDay;
                            await StorageService.updateSubject(subject);
                          } else {
                            await StorageService.addSubject(Subject(
                              name: name,
                              roomNumber: room,
                              time: timeStr,
                              dayOfWeek: selectedDay,
                            ));
                          }

                          if (context.mounted) Navigator.pop(context);
                          setState(() {});
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: Text(isEditing ? 'Save Changes' : 'Add Subject'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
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

  String _shortDayName(int weekday) {
    const days = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday];
  }
}
