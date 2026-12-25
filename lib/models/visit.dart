class VisitModel {
  const VisitModel({
    required this.id,
    this.visitDate,
    required this.purpose,
    this.notes,
    this.createdAt,
  });

  final int id;
  final String? visitDate;
  final String purpose;
  final String? notes;
  final String? createdAt;

  factory VisitModel.fromJson(Map<String, dynamic> json) {
    return VisitModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      visitDate: json['visit_date']?.toString(),
      purpose: json['purpose']?.toString() ?? '-',
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
