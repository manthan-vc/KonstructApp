import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../constant/color_constant.dart';
import '../../../widget/custom_text_t.dart';

class ScheduleCard extends StatelessWidget {
  final String title;
  final String stage;
  final String startDate; // String from API
  final String endDate;   // String from API

  const ScheduleCard({
    super.key,
    required this.title,
    required this.stage,
    required this.startDate,
    required this.endDate,
  });

  /// ✅ Parse String → DateTime safely
  DateTime get _startDate => DateTime.parse(startDate);
  DateTime get _endDate => DateTime.parse(endDate);

  int get totalDays => _endDate.difference(_startDate).inDays;

  int get passedDays =>
      DateTime.now().difference(_startDate).inDays.clamp(0, totalDays);

  double get progress =>
      totalDays <= 0 ? 1 : passedDays / totalDays;

  String get statusText {
    final daysLeft = _endDate.difference(DateTime.now()).inDays;

    if (daysLeft == 0) return "Due today";
    if (daysLeft > 0) return "$daysLeft days left";
    return "Overdue";
  }

  Color get statusColor {
    if (statusText == "Due today") return Colors.orange;
    if (statusText == "Overdue") return Colors.red;
    return Colors.deepOrange;
  }

  String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title Row
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: ColorConstant.secondary.withValues(alpha: 0.02),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.calendar_today,
                    color: ColorConstant.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TText(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          /// Stage Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: ColorConstant.secondary.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TText(
              stage,
              style: TextStyle(
                fontSize: 12,
                color: ColorConstant.primary,
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// Dates
          TText(
            "End: ${formatDate(_endDate)} • Start: ${formatDate(_startDate)}",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),

          const SizedBox(height: 12),

          /// Progress bar
          Row(
            children: [
              TText(formatDate(_startDate),
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConstant.primary
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TText(formatDate(_endDate),
                  style: const TextStyle(fontSize: 12)),
            ],
          ),

          const SizedBox(height: 12),

          /// Status Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TText(
              statusText,
              style: TextStyle(color: statusColor, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
