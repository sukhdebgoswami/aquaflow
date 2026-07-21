import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final String status;

  const StatusChip({super.key, required this.label, required this.status});

  Color get _color {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'accepted_processing':
        return AppColors.primary;
      case 'fulfilled':
      case 'paid':
        return AppColors.accent;
      case 'part_paid':
        return AppColors.primary;
      case 'rejected':
      case 'disputed':
        return AppColors.danger;
      case 'cancelled':
        return AppColors.textMuted;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
