import 'category.dart';

class BookModel {
  const BookModel({
    required this.id,
    required this.isbn,
    required this.title,
    this.author,
    this.publisher,
    this.publicationYear,
    this.jumlahHalaman,
    this.rackLocation,
    this.sinopsis,
    this.coverUrl,
    this.totalStock = 0,
    this.availableStock = 0,
    this.category,
  });

  final int id;
  final String isbn;
  final String title;
  final String? author;
  final String? publisher;
  final int? publicationYear;
  final int? jumlahHalaman;
  final String? rackLocation;
  final String? sinopsis;
  final String? coverUrl;
  final int totalStock;
  final int availableStock;
  final CategoryModel? category;

  bool get isAvailable => availableStock > 0;

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      isbn: json['isbn']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString(),
      publisher: json['publisher']?.toString(),
      publicationYear: (json['publication_year'] as num?)?.toInt(),
      jumlahHalaman: (json['jumlah_halaman'] as num?)?.toInt(),
      rackLocation: json['rack_location']?.toString(),
      sinopsis: json['sinopsis']?.toString(),
      coverUrl: json['cover_url']?.toString(),
      totalStock: (json['total_stock'] as num?)?.toInt() ?? 0,
      availableStock: (json['available_stock'] as num?)?.toInt() ?? 0,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'isbn': isbn,
      'title': title,
      'author': author,
      'publisher': publisher,
      'publication_year': publicationYear,
      'jumlah_halaman': jumlahHalaman,
      'rack_location': rackLocation,
      'sinopsis': sinopsis,
      'cover_url': coverUrl,
      'total_stock': totalStock,
      'available_stock': availableStock,
      if (category != null)
        'category': {
          'id': category!.id,
          'code': category!.code,
          'name': category!.name,
          'type': category!.type,
        },
    };
  }
}
