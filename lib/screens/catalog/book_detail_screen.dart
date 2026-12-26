import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/book_cover.dart';
import '../cart/cart_screen.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.book});

  final BookModel book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().refreshProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final cart = context.watch<CartProvider>();
    final user = context.watch<AuthProvider>().user;
    final inCart = cart.contains(book.id);
    final isAlumni = user?.isLulus == true;
    final hasUnfinishedLoans = user?.hasUnfinishedLoans == true;
    final blockedByActiveLoan = !isAlumni && hasUnfinishedLoans && !inCart;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
            icon: Badge.count(
              isLabelVisible: cart.count > 0,
              count: cart.count,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(
                  coverUrl: book.coverUrl,
                  width: 112,
                  height: 160,
                  borderRadius: 14,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (book.category != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            book.category!.name,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author ?? 'Penulis tidak diketahui',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: book.isAvailable
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          book.isAvailable
                              ? 'Tersedia: ${book.availableStock} dari ${book.totalStock} eks'
                              : 'Stok Kosong',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: book.isAvailable
                                ? AppTheme.success
                                : AppTheme.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InfoRow(label: 'ISBN', value: book.isbn),
                    const Divider(height: 20),
                    _InfoRow(label: 'Penerbit', value: book.publisher ?? '-'),
                    const Divider(height: 20),
                    _InfoRow(
                      label: 'Tahun Terbit',
                      value: book.publicationYear?.toString() ?? '-',
                    ),
                    const Divider(height: 20),
                    _InfoRow(
                      label: 'Jumlah Halaman',
                      value: book.jumlahHalaman != null
                          ? '${book.jumlahHalaman} halaman'
                          : '-',
                    ),
                    const Divider(height: 20),
                    _InfoRow(
                      label: 'Lokasi Rak',
                      value: book.rackLocation ?? '-',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sinopsis',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  (book.sinopsis ?? '').trim().isNotEmpty
                      ? book.sinopsis!.trim()
                      : 'Belum ada sinopsis untuk buku ini.',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (blockedByActiveLoan) ...[
                const Text(
                  'Tidak dapat meminjam karena masih ada pinjaman yang berjalan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              FilledButton.icon(
                onPressed: isAlumni || blockedByActiveLoan
                    ? null
                    : inCart
                        ? () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
                              ),
                            )
                        : !book.isAvailable
                            ? null
                            : () async {
                                final err = await cart.add(book);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err ??
                                          "'${book.title}' ditambahkan ke keranjang.",
                                    ),
                                  ),
                                );
                              },
                icon: Icon(
                  inCart
                      ? Icons.shopping_bag_rounded
                      : Icons.add_shopping_cart_rounded,
                ),
                label: Text(
                  isAlumni
                      ? 'Alumni Tidak Dapat Meminjam'
                      : inCart
                          ? 'Lihat Keranjang'
                          : !book.isAvailable
                              ? 'Stok Kosong'
                              : 'Tambah ke Keranjang',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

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
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
