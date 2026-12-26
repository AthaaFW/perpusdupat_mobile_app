import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/loan_receipt.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/status_badge.dart';

class ReceiptDetailScreen extends StatefulWidget {
  const ReceiptDetailScreen({super.key, required this.receiptId});

  final int receiptId;

  @override
  State<ReceiptDetailScreen> createState() => _ReceiptDetailScreenState();
}

class _ReceiptDetailScreenState extends State<ReceiptDetailScreen> {
  LoanReceiptModel? _receipt;
  bool _loading = true;
  bool _acting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = context.read<AuthProvider>();
    try {
      final res = await auth.api.get('/loan-receipts/${widget.receiptId}');
      final data = res['data'];
      if (data is Map<String, dynamic> && mounted) {
        setState(() => _receipt = LoanReceiptModel.fromJson(data));
      }
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await auth.handleUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancelReceipt() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pengajuan?'),
        content: const Text(
          'Pengajuan peminjaman ini akan dibatalkan dan tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              minimumSize: const Size(88, 40),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    await _runAction('/loan-receipts/${widget.receiptId}/cancel');
  }

  Future<void> _requestExtension() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajukan Perpanjangan?'),
        content: const Text(
          'Permintaan perpanjangan hanya dapat diajukan 1 kali sebelum tanggal jatuh tempo dan menunggu persetujuan pustakawan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ajukan'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    await _runAction('/loan-receipts/${widget.receiptId}/extend');
  }

  Future<void> _runAction(String path) async {
    setState(() => _acting = true);
    final auth = context.read<AuthProvider>();
    try {
      final res = await auth.api.post(path);
      final data = res['data'];
      await auth.refreshProfile();
      if (!mounted) return;
      if (data is Map<String, dynamic>) {
        setState(() => _receipt = LoanReceiptModel.fromJson(data));
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'Berhasil diproses.'),
        ),
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await auth.handleUnauthorized();
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          content: Text(e.message),
        ),
      );
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Struk')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || receipt == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error ?? 'Struk tidak ditemukan.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _load,
                          child: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      receipt.receiptNumber,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  StatusBadge.fromReceiptStatus(receipt.status),
                                ],
                              ),
                              const Divider(height: 24),
                              _DetailRow(
                                label: 'Tanggal Pinjam',
                                value: formatDateId(receipt.loanDate),
                              ),
                              const SizedBox(height: 8),
                              _DetailRow(
                                label: 'Jatuh Tempo',
                                value: formatDateId(receipt.dueDate),
                              ),
                              if (receipt.extensionStatus != null) ...[
                                const SizedBox(height: 8),
                                _DetailRow(
                                  label: 'Status Perpanjangan',
                                  value: extensionStatusLabel(
                                    receipt.extensionStatus,
                                  ),
                                ),
                              ],
                              if ((receipt.extensionNotes ?? '')
                                  .trim()
                                  .isNotEmpty) ...[
                                const SizedBox(height: 8),
                                _DetailRow(
                                  label: 'Catatan Perpanjangan',
                                  value: receipt.extensionNotes!,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Daftar Buku (${receipt.loans.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...receipt.loans.map(
                        (loan) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BookCover(
                                    coverUrl: loan.book?.coverUrl,
                                    width: 48,
                                    height: 68,
                                    borderRadius: 8,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          loan.book?.title ?? 'Buku',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${loan.book?.author ?? '-'} • Rak ${loan.book?.rackLocation ?? '-'}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        StatusBadge.fromLoanStatus(loan.status),
                                        if ((loan.librarianNotes ?? '')
                                            .trim()
                                            .isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            'Catatan: ${loan.librarianNotes}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: receipt != null &&
              (receipt.canBeCancelled || receipt.canBeExtended)
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppTheme.border)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (receipt.canBeExtended)
                      FilledButton.icon(
                        onPressed: _acting ? null : _requestExtension,
                        icon: const Icon(Icons.update_rounded),
                        label: const Text('Ajukan Perpanjangan'),
                      ),
                    if (receipt.canBeCancelled)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: const BorderSide(color: Color(0xFFFCA5A5)),
                        ),
                        onPressed: _acting ? null : _cancelReceipt,
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Batalkan Pengajuan'),
                      ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
