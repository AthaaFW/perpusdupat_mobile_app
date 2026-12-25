class LoanBookSummary {
  const LoanBookSummary({
    required this.id,
    required this.isbn,
    required this.title,
    this.author,
    this.rackLocation,
    this.coverUrl,
  });

  final int id;
  final String isbn;
  final String title;
  final String? author;
  final String? rackLocation;
  final String? coverUrl;

  factory LoanBookSummary.fromJson(Map<String, dynamic> json) {
    return LoanBookSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      isbn: json['isbn']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString(),
      rackLocation: json['rack_location']?.toString(),
      coverUrl: json['cover_url']?.toString(),
    );
  }
}

class LoanItemModel {
  const LoanItemModel({
    required this.id,
    required this.bookId,
    required this.quantity,
    required this.status,
    this.loanDate,
    this.dueDate,
    this.returnDate,
    this.librarianNotes,
    this.book,
  });

  final int id;
  final int bookId;
  final int quantity;
  final String status;
  final String? loanDate;
  final String? dueDate;
  final String? returnDate;
  final String? librarianNotes;
  final LoanBookSummary? book;

  factory LoanItemModel.fromJson(Map<String, dynamic> json) {
    return LoanItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookId: (json['book_id'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      status: json['status']?.toString() ?? '',
      loanDate: json['loan_date']?.toString(),
      dueDate: json['due_date']?.toString(),
      returnDate: json['return_date']?.toString(),
      librarianNotes: json['librarian_notes']?.toString(),
      book: json['book'] is Map<String, dynamic>
          ? LoanBookSummary.fromJson(json['book'] as Map<String, dynamic>)
          : null,
    );
  }
}

class LoanReceiptModel {
  const LoanReceiptModel({
    required this.id,
    required this.receiptNumber,
    required this.status,
    this.loanType,
    this.loanDate,
    this.dueDate,
    this.createdAt,
    this.extensionStatus,
    this.extensionCount = 0,
    this.extensionNotes,
    this.canBeExtended = false,
    this.canBeCancelled = false,
    this.loans = const [],
  });

  final int id;
  final String receiptNumber;
  final String status;
  final String? loanType;
  final String? loanDate;
  final String? dueDate;
  final String? createdAt;
  final String? extensionStatus;
  final int extensionCount;
  final String? extensionNotes;
  final bool canBeExtended;
  final bool canBeCancelled;
  final List<LoanItemModel> loans;

  factory LoanReceiptModel.fromJson(Map<String, dynamic> json) {
    final rawLoans = json['loans'];
    final loansList = rawLoans is List
        ? rawLoans
            .whereType<Map<String, dynamic>>()
            .map(LoanItemModel.fromJson)
            .toList()
        : <LoanItemModel>[];

    return LoanReceiptModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      receiptNumber: json['receipt_number']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      loanType: json['loan_type']?.toString(),
      loanDate: json['loan_date']?.toString(),
      dueDate: json['due_date']?.toString(),
      createdAt: json['created_at']?.toString(),
      extensionStatus: json['extension_status']?.toString(),
      extensionCount: (json['extension_count'] as num?)?.toInt() ?? 0,
      extensionNotes: json['extension_notes']?.toString(),
      canBeExtended: json['can_be_extended'] == true,
      canBeCancelled: json['can_be_cancelled'] == true,
      loans: loansList,
    );
  }
}
