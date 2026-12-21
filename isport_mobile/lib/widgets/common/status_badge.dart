import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/constants/sport_constants.dart';

/// Pastille de statut `.badge`, `.badge.complet`, `.badge.annule`.
class StatusBadge extends StatelessWidget {
  final String label;
  final String? statut;

  const StatusBadge({
    super.key,
    required this.label,
    this.statut,
  });

  factory StatusBadge.fromStatut(String statut, {Key? key}) {
    return StatusBadge(
      key: key,
      label: SportConstants.labelStatut(statut),
      statut: statut,
    );
  }

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.softGreen;
    Color fg = AppColors.green;

    if (statut == 'COMPLET') {
      bg = AppColors.completBg;
      fg = AppColors.completText;
    } else if (statut == 'ANNULE') {
      bg = AppColors.errorBg;
      fg = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
