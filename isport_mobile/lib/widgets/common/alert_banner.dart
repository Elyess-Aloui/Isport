import 'package:flutter/material.dart';
import '../../app/theme.dart';

enum AlertVariant { success, error }

/// Bandeau `.alert.success` / `.alert.error` identique à `styles.css`.
class AlertBanner extends StatelessWidget {
  final String message;
  final AlertVariant variant;

  const AlertBanner({
    super.key,
    required this.message,
    required this.variant,
  });

  const AlertBanner.success(this.message, {super.key})
      : variant = AlertVariant.success;

  const AlertBanner.error(this.message, {super.key})
      : variant = AlertVariant.error;

  @override
  Widget build(BuildContext context) {
    final isError = variant == AlertVariant.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isError ? AppColors.errorBg : AppColors.softGreen,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: isError ? AppColors.error : AppColors.green,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
