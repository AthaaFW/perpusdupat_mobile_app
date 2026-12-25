const List<String> _monthsId = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String formatDateId(String? isoDate) {
  if (isoDate == null || isoDate.isEmpty) return '-';
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;
  return '${parsed.day} ${_monthsId[parsed.month - 1]} ${parsed.year}';
}

String receiptStatusLabel(String status) {
  switch (status) {
    case 'menunggu_persetujuan':
      return 'Menunggu';
    case 'disetujui':
      return 'Dipinjam';
    case 'dikembalikan':
      return 'Dikembalikan';
    case 'ditolak':
      return 'Ditolak/Batal';
    default:
      return status;
  }
}

String loanStatusLabel(String status) {
  switch (status) {
    case 'menunggu_persetujuan':
      return 'Menunggu';
    case 'dipinjam':
      return 'Dipinjam';
    case 'terlambat':
      return 'Terlambat';
    case 'kembali':
      return 'Kembali';
    case 'ditolak':
      return 'Ditolak/Batal';
    default:
      return status;
  }
}

String extensionStatusLabel(String? status) {
  switch (status) {
    case 'menunggu_persetujuan':
      return 'Menunggu Persetujuan';
    case 'disetujui':
      return 'Disetujui';
    case 'ditolak':
      return 'Ditolak';
    default:
      return '-';
  }
}
