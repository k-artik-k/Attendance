class AttendanceLogic {
  /// If attendance >= 75%: returns how many classes can be skipped
  /// If attendance < 75%: returns how many classes must be attended in a row
  static int calculateSkips(int attended, int total) {
    if (total == 0) return 0;
    double target = 0.75;
    if ((attended / total) >= target) {
      // How many can you skip?
      return ((attended - (target * total)) / target).floor();
    } else {
      // How many must you attend in a row?
      return ((target * total - attended) / (1 - target)).ceil();
    }
  }

  static bool isAboveTarget(int attended, int total) {
    if (total == 0) return true;
    return (attended / total) >= 0.75;
  }

  static double percentage(int attended, int total) {
    if (total == 0) return 100.0;
    return (attended / total) * 100;
  }

  /// Check if current time matches a subject's scheduled time
  /// (within 15 minutes after start)
  static bool isCurrentlyInClass(String scheduledTime) {
    final now = DateTime.now();
    final parts = scheduledTime.split(':');
    if (parts.length != 2) return false;
    final hour = int.tryParse(parts[0]) ?? -1;
    final minute = int.tryParse(parts[1]) ?? -1;
    if (hour < 0 || minute < 0) return false;

    final scheduledDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    final diff = now.difference(scheduledDateTime).inMinutes;
    // Auto-mark if within 0-15 minutes after class start
    return diff >= 0 && diff <= 15;
  }
}
