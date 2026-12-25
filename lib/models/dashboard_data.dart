import 'book.dart';
import 'category.dart';
import 'loan_receipt.dart';

class DashboardStats {
  const DashboardStats({
    this.pendingLoans = 0,
    this.activeLoans = 0,
    this.completedLoans = 0,
    this.totalVisits = 0,
    this.hasUnfinishedLoans = false,
  });

  final int pendingLoans;
  final int activeLoans;
  final int completedLoans;
  final int totalVisits;
  final bool hasUnfinishedLoans;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      pendingLoans: (json['pending_loans'] as num?)?.toInt() ?? 0,
      activeLoans: (json['active_loans'] as num?)?.toInt() ?? 0,
      completedLoans: (json['completed_loans'] as num?)?.toInt() ?? 0,
      totalVisits: (json['total_visits'] as num?)?.toInt() ?? 0,
      hasUnfinishedLoans: json['has_unfinished_loans'] == true,
    );
  }
}

class DashboardData {
  const DashboardData({
    required this.stats,
    required this.recentReceipts,
    required this.bestReadingBooks,
    required this.categories,
  });

  final DashboardStats stats;
  final List<LoanReceiptModel> recentReceipts;
  final List<BookModel> bestReadingBooks;
  final List<CategoryModel> categories;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      stats: DashboardStats.fromJson(
        (json['stats'] as Map<String, dynamic>?) ?? const {},
      ),
      recentReceipts: ((json['recent_receipts'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LoanReceiptModel.fromJson)
          .toList(),
      bestReadingBooks: ((json['best_reading_books'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(BookModel.fromJson)
          .toList(),
      categories: ((json['categories'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList(),
    );
  }
}
