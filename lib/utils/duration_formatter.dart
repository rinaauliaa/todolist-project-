/// Mengubah durasi menjadi teks yang mudah dibaca.
class DurationFormatter {
  const DurationFormatter._();

  /// Contoh hasil:
  /// - 30 menit
  /// - 2 jam 30 menit
  /// - 1 hari 2 jam 30 menit
  static String format(Duration? duration) {
    if (duration == null || duration.isNegative) return 'Belum diatur';
    final totalMinutes = duration.inMinutes;
    if (totalMinutes == 0) return '0 menit';

    final days = totalMinutes ~/ (24 * 60);
    final hours = (totalMinutes % (24 * 60)) ~/ 60;
    final minutes = totalMinutes % 60;

    final parts = <String>[];
    if (days > 0) parts.add('$days hari');
    if (hours > 0) parts.add('$hours jam');
    if (minutes > 0) parts.add('$minutes menit');
    return parts.join(' ');
  }

  static String fromMinutes(int? minutes) {
    if (minutes == null || minutes < 0) return 'Belum diatur';
    return format(Duration(minutes: minutes));
  }
}
