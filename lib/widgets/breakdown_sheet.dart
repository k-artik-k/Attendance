// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/storage_service.dart';

class BreakdownSheet extends StatelessWidget {
  const BreakdownSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BreakdownSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = StorageService.subjectWiseStats();
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textMuted.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text('Subject-wise Breakdown', style: AppTheme.sectionHeader()),
          const SizedBox(height: 8),
          Text(
            'Overview of your attendance per subject',
            style: AppTheme.cardSubtitle(),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: stats.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.school_outlined,
                            size: 48, color: AppTheme.textMuted.withOpacity(0.4)),
                        const SizedBox(height: 12),
                        Text('No subjects added yet',
                            style: AppTheme.cardSubtitle()),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: stats.length,
                    itemBuilder: (context, index) {
                      final name = stats.keys.elementAt(index);
                      final data = stats[name]!;
                      final total = data['total']!;
                      final attended = data['attended']!;
                      final pct = total > 0 ? (attended / total * 100) : 100.0;
                      final isGood = pct >= 75;
                      final missed = total - attended;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: AppTheme.borderRadius,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: AppTheme.cardTitle(),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isGood
                                        ? AppTheme.attended.withOpacity(0.1)
                                        : AppTheme.missed.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${pct.toStringAsFixed(1)}%',
                                    style: AppTheme.cardSubtitle().copyWith(
                                      color: isGood
                                          ? AppTheme.attended
                                          : AppTheme.missed,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Mini progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: SizedBox(
                                height: 6,
                                child: Row(
                                  children: [
                                    if (attended > 0)
                                      Expanded(
                                        flex: attended,
                                        child: Container(
                                            color: AppTheme.attended),
                                      ),
                                    if (missed > 0)
                                      Expanded(
                                        flex: missed,
                                        child: Container(
                                            color: AppTheme.missed),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _chip('Attended: $attended', AppTheme.attended),
                                const SizedBox(width: 8),
                                _chip('Missed: $missed', AppTheme.missed),
                                const SizedBox(width: 8),
                                _chip('Total: $total', AppTheme.textMuted),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color color) {
    return Text(
      text,
      style: AppTheme.cardSubtitle().copyWith(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
