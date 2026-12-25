class UserModel {
  const UserModel({
    required this.id,
    required this.nisNip,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.kelas,
    this.angkatan,
    this.status = 'aktif',
    this.isLulus = false,
  });

  final int id;
  final String nisNip;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? kelas;
  final String? angkatan;
  final String status;
  final bool isLulus;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nisNip: json['nis_nip']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'murid',
      phone: json['phone']?.toString(),
      kelas: json['kelas']?.toString(),
      angkatan: json['angkatan']?.toString(),
      status: json['status']?.toString() ?? 'aktif',
      isLulus: json['is_lulus'] == true || json['status'] == 'lulus',
    );
  }
}
