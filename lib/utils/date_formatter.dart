class DateFormatter {
  const DateFormatter._();

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Menampilkan tanggal dalam format Indonesia, misalnya "9 Desember 2026".
  static String format(String? value) {
    if (value == null || value.isEmpty) return 'Belum diatur';
    final parsed = _parse(value);
    if (parsed == null) return value;
    return _date(parsed);
  }

  static String formatDate(DateTime date) => _date(date);

  /// Menampilkan "Senin, 9 Desember 2026".
  static String formatLong(DateTime date) =>
      '${_days[date.weekday - 1]}, ${_date(date)}';

  /// Menampilkan "08:00" atau "Belum diatur".
  static String formatTime(String? value) {
    if (value == null || value.isEmpty) return 'Belum diatur';
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value.trim());
    if (match == null) return value;
    final hours = int.tryParse(match.group(1) ?? '');
    final minutes = match.group(2);
    if (hours == null || minutes == null) return value;
    return '${hours.toString().padLeft(2, '0')}:$minutes';
  }

  static String formatTimeRange(String? start, String? end) {
    if ((start == null || start.isEmpty) && (end == null || end.isEmpty)) {
      return 'Belum diatur';
    }
    return '${formatTime(start)} - ${formatTime(end)}';
  }

  /// Menampilkan "9 Desember 2026, 08:00".
  static String formatDateTime(String? date, String? time) =>
      '${format(date)}, ${formatTime(time)}';

  static String today() => formatLong(DateTime.now());

  static DateTime? _parse(String value) {
    final trimmed = value.trim();
    final dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(trimmed);
    if (dateOnly != null) {
      return DateTime(
        int.parse(dateOnly.group(1)!),
        int.parse(dateOnly.group(2)!),
        int.parse(dateOnly.group(3)!),
      );
    }
    final parsed = DateTime.tryParse(trimmed);
    return parsed?.toLocal();
  }

  static String _date(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';
}
