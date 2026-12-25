class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.code,
    required this.name,
    this.type,
    this.booksCount,
  });

  final int id;
  final String code;
  final String name;
  final String? type;
  final int? booksCount;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString(),
      booksCount: (json['books_count'] as num?)?.toInt(),
    );
  }
}
