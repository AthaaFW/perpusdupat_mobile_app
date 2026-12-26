import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../models/book.dart';
import '../../models/category.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/book_cover.dart';
import '../cart/cart_screen.dart';
import 'book_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;

  List<CategoryModel> _categories = [];
  List<BookModel> _books = [];
  int? _selectedCategoryId;
  bool _onlyAvailable = false;

  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _loadCategories();
    _fetchBooks(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 200 &&
        !_loadingMore &&
        !_loading &&
        _page < _lastPage) {
      _fetchBooks(reset: false);
    }
  }

  Future<void> _loadCategories() async {
    final auth = context.read<AuthProvider>();
    try {
      final res = await auth.api.get('/categories');
      final raw = res['categories'];
      if (raw is List && mounted) {
        setState(() {
          _categories = raw
              .whereType<Map<String, dynamic>>()
              .map(CategoryModel.fromJson)
              .toList();
        });
      }
    } catch (_) {
      // Categories filter is optional if offline
    }
  }

  Future<void> _fetchBooks({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _page = 1;
      });
    } else {
      setState(() => _loadingMore = true);
    }

    final auth = context.read<AuthProvider>();
    final nextPage = reset ? 1 : _page + 1;
    final query = <String, String>{
      'page': '$nextPage',
      'per_page': '15',
      if (_searchCtrl.text.trim().isNotEmpty)
        'search': _searchCtrl.text.trim(),
      if (_selectedCategoryId != null) 'category_id': '$_selectedCategoryId',
      if (_onlyAvailable) 'available': '1',
    };

    try {
      final res = await auth.api.get('/books', query: query);
      final raw = res['data'];
      final meta = res['meta'] as Map<String, dynamic>?;
      final fetched = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(BookModel.fromJson)
              .toList()
          : <BookModel>[];

      if (!mounted) return;
      setState(() {
        if (reset) {
          _books = fetched;
        } else {
          _books.addAll(fetched);
        }
        _page = (meta?['current_page'] as num?)?.toInt() ?? nextPage;
        _lastPage = (meta?['last_page'] as num?)?.toInt() ?? nextPage;
      });
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await auth.handleUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _fetchBooks(reset: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Buku'),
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
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari judul, penulis, ISBN, rak...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          _fetchBooks(reset: true);
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('Tersedia saja'),
                  selected: _onlyAvailable,
                  onSelected: (val) {
                    setState(() => _onlyAvailable = val);
                    _fetchBooks(reset: true);
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _selectedCategoryId == null,
                  onSelected: (_) {
                    setState(() => _selectedCategoryId = null);
                    _fetchBooks(reset: true);
                  },
                ),
                ..._categories.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(c.name),
                      selected: _selectedCategoryId == c.id,
                      onSelected: (_) {
                        setState(() => _selectedCategoryId = c.id);
                        _fetchBooks(reset: true);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null && _books.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => _fetchBooks(reset: true),
                                child: const Text('Muat Ulang'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _books.isEmpty
                        ? const Center(
                            child: Text(
                              'Tidak ada buku yang cocok.',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () => _fetchBooks(reset: true),
                            child: GridView.builder(
                              controller: _scrollCtrl,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 20),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.62,
                              ),
                              itemCount:
                                  _books.length + (_loadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= _books.length) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                final book = _books[index];
                                final inCart = cart.contains(book.id);
                                return Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            BookDetailScreen(book: book),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              BookCover(
                                                coverUrl: book.coverUrl,
                                                width: double.infinity,
                                                height: double.infinity,
                                                borderRadius: 0,
                                              ),
                                              if (inCart)
                                                Positioned(
                                                  top: 8,
                                                  right: 8,
                                                  child: Container(
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Colors.white,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    child: const Icon(
                                                      Icons
                                                          .check_circle_rounded,
                                                      color: AppTheme.primary,
                                                      size: 20,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (book.category != null) ...[
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppTheme.primarySoft,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    book.category!.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: AppTheme.primary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                              ],
                                              Text(
                                                book.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                  height: 1.25,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                book.author ?? '-',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppTheme.textSecondary,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                'Stok ${book.availableStock}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: book.isAvailable
                                                      ? AppTheme.success
                                                      : AppTheme.danger,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
