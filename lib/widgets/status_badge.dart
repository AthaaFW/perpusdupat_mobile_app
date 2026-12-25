import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  factory StatusBadge.fromReceiptStatus(String status) {
    return switch (status) {
      'menunggu_persetujuan' => StatusBadge(
          label: receiptStatusLabel(status),
          color: AppTheme.warning,
          backgroundColor: const Color(0xFFFEF3C7),
        ),
      'disetujui' => StatusBadge(
          label: receiptStatusLabel(status),
          color: AppTheme.primary,
          backgroundColor: AppTheme.primarySoft,
        ),
      'dikembalikan' => StatusBadge(
          label: receiptStatusLabel(status),
          color: AppTheme.success,
          backgroundColor: const Color(0xFFDCFCE7),
        ),
      'ditolak' => StatusBadge(
          label: receiptStatusLabel(status),
          color: AppTheme.danger,
          backgroundColor: const Color(0xFFFEE2E2),
        ),
      _ => StatusBadge(
          label: receiptStatusLabel(status),
          color: AppTheme.textSecondary,
          backgroundColor: const Color(0xFFF1F5F9),
        ),
    };
  }

  factory StatusBadge.fromLoanStatus(String status) {
    return switch (status) {
      'menunggu_persetujuan' => StatusBadge(
          label: loanStatusLabel(status),
          color: AppTheme.warning,
          backgroundColor: const Color(0xFFFEF3C7),
        ),
      'dipinjam' => StatusBadge(
          label: loanStatusLabel(status),
          color: AppTheme.primary,
          backgroundColor: AppTheme.primarySoft,
        ),
      'kembali' => StatusBadge(
          label: loanStatusLabel(status),
          color: AppTheme.success,
          backgroundColor: const Color(0xFFDCFCE7),
        ),
      'terlambat' || 'ditolak' => StatusBadge(
          label: loanStatusLabel(status),
          color: AppTheme.danger,
          backgroundColor: const Color(0xFFFEE2E2),
        ),
      _ => StatusBadge(
          label: loanStatusLabel(status),
          color: AppTheme.textSecondary,
          backgroundColor: const Color(0xFFF1F5F9),
        ),
    };
  }

  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
