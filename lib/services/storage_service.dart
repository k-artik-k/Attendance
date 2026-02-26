import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject.dart';

class StorageService {
  static const String subjectsBox = 'subjects';
  static const String recordsBox = 'records';
  static const String settingsBox = 'settings';

  static late Box<Subject> _subjectsBox;
  static late Box<AttendanceRecord> _recordsBox;
  static late Box _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(AttendanceRecordAdapter());
    _subjectsBox = await Hive.openBox<Subject>(subjectsBox);
    _recordsBox = await Hive.openBox<AttendanceRecord>(recordsBox);
    _settingsBox = await Hive.openBox(settingsBox);
  }

  // ─── Subjects ────────────────────────────────────────────
  static List<Subject> getAllSubjects() => _subjectsBox.values.toList();

  static List<Subject> getSubjectsForDay(int dayOfWeek) =>
      _subjectsBox.values
          .where((s) => s.dayOfWeek == dayOfWeek)
          .toList()
        ..sort((a, b) => a.time.compareTo(b.time));

  static Future<void> addSubject(Subject subject) async {
    await _subjectsBox.add(subject);
  }

  static Future<void> updateSubject(Subject subject) async {
    await subject.save();
  }

  static Future<void> deleteSubject(Subject subject) async {
    // Also delete related attendance records
    final keys = _recordsBox.keys.where((key) {
      final record = _recordsBox.get(key);
      return record?.subjectName == subject.name;
    }).toList();
    for (final key in keys) {
      await _recordsBox.delete(key);
    }
    await subject.delete();
  }

  // ─── Attendance Records ──────────────────────────────────
  static Future<void> addRecord(AttendanceRecord record) async {
    await _recordsBox.add(record);
  }

  static List<AttendanceRecord> getRecordsForSubject(String subjectName) =>
      _recordsBox.values
          .where((r) => r.subjectName == subjectName)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  static AttendanceRecord? getTodayRecord(String subjectName) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    try {
      return _recordsBox.values.firstWhere(
        (r) =>
            r.subjectName == subjectName &&
            r.date.year == today.year &&
            r.date.month == today.month &&
            r.date.day == today.day,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> markAttendance(
      String subjectName, String status) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Find existing record for today
    final existingRecord = getTodayRecord(subjectName);

    // Find the subject
    final subject = _subjectsBox.values
        .where((s) => s.name == subjectName)
        .toList();

    if (subject.isEmpty) return;
    final sub = subject.first;

    if (existingRecord != null) {
      // Undo previous status
      if (existingRecord.status == 'P') {
        sub.attendedClasses--;
        sub.totalClasses--;
      } else if (existingRecord.status == 'A') {
        sub.totalClasses--;
      }
      existingRecord.status = status;
      await existingRecord.save();
    } else {
      await addRecord(AttendanceRecord(
        subjectName: subjectName,
        date: today,
        status: status,
      ));
    }

    // Apply new status
    if (status == 'P') {
      sub.attendedClasses++;
      sub.totalClasses++;
    } else if (status == 'A') {
      sub.totalClasses++;
    }

    await sub.save();
  }

  static Future<void> markCancelled(
      String subjectName, DateTime date) async {
    final subject = _subjectsBox.values
        .where((s) => s.name == subjectName)
        .toList();
    if (subject.isEmpty) return;
    final sub = subject.first;

    // Check if there's a record for that date
    try {
      final record = _recordsBox.values.firstWhere(
        (r) =>
            r.subjectName == subjectName &&
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day,
      );
      // Undo previous status
      if (record.status == 'P') {
        sub.attendedClasses--;
        sub.totalClasses--;
      } else if (record.status == 'A') {
        sub.totalClasses--;
      }
      record.status = 'C';
      await record.save();
    } catch (_) {
      // No record for that date, just add a cancelled record
      await addRecord(AttendanceRecord(
        subjectName: subjectName,
        date: date,
        status: 'C',
      ));
    }

    await sub.save();
  }

  // ─── Aggregate Stats ────────────────────────────────────
  static int totalAttended() =>
      _subjectsBox.values.fold(0, (sum, s) => sum + s.attendedClasses);

  static int totalClasses() =>
      _subjectsBox.values.fold(0, (sum, s) => sum + s.totalClasses);

  static double overallPercentage() {
    final total = totalClasses();
    if (total == 0) return 100.0;
    return (totalAttended() / total) * 100;
  }

  static int overallSkips() {
    final attended = totalAttended();
    final total = totalClasses();
    if (total == 0) return 0;
    double target = 0.75;
    if ((attended / total) >= target) {
      return ((attended - (target * total)) / target).floor();
    } else {
      return ((target * total - attended) / (1 - target)).ceil();
    }
  }

  static bool isAboveTarget() {
    final total = totalClasses();
    if (total == 0) return true;
    return (totalAttended() / total) >= 0.75;
  }

  // ─── Reset ──────────────────────────────────────────────
  static Future<void> resetSemester() async {
    await _subjectsBox.clear();
    await _recordsBox.clear();
    await _settingsBox.clear();
  }

  // ─── Unique Subject Names ───────────────────────────────
  static List<String> uniqueSubjectNames() {
    final names = <String>{};
    for (final s in _subjectsBox.values) {
      names.add(s.name);
    }
    return names.toList()..sort();
  }

  // ─── Get aggregated stats per subject name ──────────────
  static Map<String, Map<String, int>> subjectWiseStats() {
    final stats = <String, Map<String, int>>{};
    for (final s in _subjectsBox.values) {
      if (stats.containsKey(s.name)) {
        stats[s.name]!['total'] =
            stats[s.name]!['total']! + s.totalClasses;
        stats[s.name]!['attended'] =
            stats[s.name]!['attended']! + s.attendedClasses;
      } else {
        stats[s.name] = {
          'total': s.totalClasses,
          'attended': s.attendedClasses,
        };
      }
    }
    return stats;
  }

  // ─── Update subject counts directly ─────────────────────
  static Future<void> updateSubjectCounts(
      String name, int total, int attended) async {
    // Get all subjects with this name and distribute changes
    final subjects =
        _subjectsBox.values.where((s) => s.name == name).toList();
    if (subjects.isEmpty) return;

    // Simple: apply to first subject, zero others
    for (int i = 0; i < subjects.length; i++) {
      if (i == 0) {
        subjects[i].totalClasses = total;
        subjects[i].attendedClasses = attended;
      } else {
        subjects[i].totalClasses = 0;
        subjects[i].attendedClasses = 0;
      }
      await subjects[i].save();
    }
  }
}
