import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.coverUrl,
    this.width = 56,
    this.height = 80,
    this.borderRadius = 10,
  });

  final String? coverUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = coverUrl;
    final hasValidUrl = url != null &&
        (url.startsWith('http://') || url.startsWith('https://'));

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: AppTheme.primarySoft,
        child: hasValidUrl
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(
        Icons.menu_book_rounded,
        color: AppTheme.primary,
        size: 26,
      ),
    );
  }
}
