import 'package:hive/hive.dart';

part 'subject.g.dart';
// ignore_for_file: deprecated_member_use

@HiveType(typeId: 0)
class Subject extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String roomNumber;

  @HiveField(2)
  String time; // "HH:mm" format

  @HiveField(3)
  int dayOfWeek; // 1=Monday .. 7=Sunday

  @HiveField(4)
  int totalClasses;

  @HiveField(5)
  int attendedClasses;

  Subject({
    required this.name,
    required this.roomNumber,
    required this.time,
    required this.dayOfWeek,
    this.totalClasses = 0,
    this.attendedClasses = 0,
  });

  double get attendancePercentage =>
      totalClasses > 0 ? (attendedClasses / totalClasses) * 100 : 100.0;

  int get missedClasses => totalClasses - attendedClasses;

  int calculateSkips() {
    if (totalClasses == 0) return 0;
    double target = 0.75;
    if ((attendedClasses / totalClasses) >= target) {
      return ((attendedClasses - (target * totalClasses)) / target).floor();
    } else {
      return ((target * totalClasses - attendedClasses) / (1 - target)).ceil();
    }
  }

  bool get isAboveTarget =>
      totalClasses == 0 || (attendedClasses / totalClasses) >= 0.75;

  String get dayName {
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
    return days[dayOfWeek];
  }
}

@HiveType(typeId: 1)
class AttendanceRecord extends HiveObject {
  @HiveField(0)
  String subjectName;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String status; // 'P', 'A', 'C' (cancelled)

  AttendanceRecord({
    required this.subjectName,
    required this.date,
    required this.status,
  });
}
