/// Status tugas yang digunakan bersama oleh Flutter dan backend.
/// Nilai ini disimpan apa adanya di database.
class TodoStatus {
  const TodoStatus._();

  static const belumDikerjakan = 'belum_dikerjakan';
  static const sedangDikerjakan = 'sedang_dikerjakan';
  static const selesai = 'selesai';

  static const values = [belumDikerjakan, sedangDikerjakan, selesai];

  /// Menormalisasi nilai dari API/database lama menjadi salah satu dari
  /// tiga status resmi. Nilai huruf besar dari versi lama tetap diterima.
  static String normalize(dynamic value) {
    final normalized = value?.toString().trim().toLowerCase();
    if (normalized == sedangDikerjakan) return sedangDikerjakan;
    if (normalized == selesai) return selesai;
    return belumDikerjakan;
  }

  static bool isValid(String? value) => values.contains(value);

  static String label(String status) {
    switch (normalize(status)) {
      case sedangDikerjakan:
        return 'Sedang Dikerjakan';
      case selesai:
        return 'Selesai';
      case belumDikerjakan:
      default:
        return 'Belum Dikerjakan';
    }
  }
}

class TodoModel {
  const TodoModel({
    required this.id,
    required this.userId,
    required this.judul,
    this.deskripsi,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.jamMulai,
    this.jamSelesai,
    required this.status,
    this.durasiMenit,
    this.foto,
    this.createdAt,
  });

  final int id;
  final int userId;
  final String judul;
  final String? deskripsi;
  final String? tanggalMulai;
  final String? tanggalSelesai;
  final String? jamMulai;
  final String? jamSelesai;
  final String status;
  final int? durasiMenit;

  /// Path foto dari backend, misalnya `/uploads/1234-foto.jpg`.
  final String? foto;
  final String? createdAt;

  /// Kompatibilitas dengan data lama yang hanya memiliki is_done.
  bool get isDone => status == TodoStatus.selesai;

  DateTime? get waktuMulaiLengkap => _combineDateTime(tanggalMulai, jamMulai);

  DateTime? get waktuSelesaiLengkap =>
      _combineDateTime(tanggalSelesai, jamSelesai);

  /// Durasi dihitung dari gabungan tanggal dan jam.
  Duration? get durasi {
    final start = waktuMulaiLengkap;
    final end = waktuSelesaiLengkap;
    if (start == null || end == null) {
      if (durasiMenit != null && durasiMenit! >= 0) {
        return Duration(minutes: durasiMenit!);
      }
      return null;
    }
    final result = end.difference(start);
    return result.isNegative ? null : result;
  }

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    final status = TodoStatus.normalize(
      json['status'] ?? _statusFromIsDone(json['is_done']),
    );

    // Fallback ini menjaga data lama yang masih memakai field tanggal,
    // waktu_mulai, dan waktu_selesai tetap dapat ditampilkan.
    final tanggalMulai = normalizeDate(
      json['tanggal_mulai'] ?? json['tanggal'],
    );
    final tanggalSelesai = normalizeDate(
      json['tanggal_selesai'] ?? json['tanggal'],
    );
    final jamMulai = normalizeTime(json['jam_mulai'] ?? json['waktu_mulai']);
    final jamSelesai = normalizeTime(
      json['jam_selesai'] ?? json['waktu_selesai'],
    );

    final durationValue = json['durasi_menit'];
    final parsedDuration = durationValue == null
        ? null
        : int.tryParse('$durationValue');

    return TodoModel(
      id: int.tryParse('${json['id']}') ?? 0,
      userId: int.tryParse('${json['user_id']}') ?? 0,
      judul: '${json['judul'] ?? ''}',
      deskripsi: json['deskripsi']?.toString(),
      tanggalMulai: tanggalMulai,
      tanggalSelesai: tanggalSelesai,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      status: status,
      durasiMenit: parsedDuration,
      foto: json['foto']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  TodoModel copyWith({
    String? judul,
    String? deskripsi,
    String? tanggalMulai,
    String? tanggalSelesai,
    String? jamMulai,
    String? jamSelesai,
    String? status,
    int? durasiMenit,
    String? foto,
  }) => TodoModel(
    id: id,
    userId: userId,
    judul: judul ?? this.judul,
    deskripsi: deskripsi ?? this.deskripsi,
    tanggalMulai: tanggalMulai ?? this.tanggalMulai,
    tanggalSelesai: tanggalSelesai ?? this.tanggalSelesai,
    jamMulai: jamMulai ?? this.jamMulai,
    jamSelesai: jamSelesai ?? this.jamSelesai,
    status: status ?? this.status,
    durasiMenit: durasiMenit ?? this.durasiMenit,
    foto: foto ?? this.foto,
    createdAt: createdAt,
  );

  /// Menyeragamkan "08:00:00" atau "8:00" menjadi "08:00".
  static String? normalizeTime(dynamic value) {
    if (value == null) return null;
    final match = RegExp(r'^(\d{1,2}):(\d{2})')
        .firstMatch(value.toString().trim());
    if (match == null) return null;
    final hours = int.tryParse(match.group(1) ?? '');
    final minutes = int.tryParse(match.group(2) ?? '');
    if (hours == null || minutes == null) return null;
    if (hours > 23 || minutes > 59) return null;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  /// Menyeragamkan tanggal ISO/date menjadi "YYYY-MM-DD".
  static String? normalizeDate(dynamic value) {
    if (value == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})')
        .firstMatch(value.toString().trim());
    if (match == null) return null;
    final year = int.tryParse(match.group(1) ?? '');
    final month = int.tryParse(match.group(2) ?? '');
    final day = int.tryParse(match.group(3) ?? '');
    if (year == null || month == null || day == null) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  static DateTime? _combineDateTime(String? tanggal, String? jam) {
    final date = normalizeDate(tanggal);
    final time = normalizeTime(jam);
    if (date == null || time == null) return null;
    final dateParts = date.split('-').map(int.parse).toList();
    final timeParts = time.split(':').map(int.parse).toList();
    return DateTime(
      dateParts[0],
      dateParts[1],
      dateParts[2],
      timeParts[0],
      timeParts[1],
    );
  }

  static String _statusFromIsDone(dynamic value) {
    final done = value == true || value == 1 || value?.toString() == '1';
    return done ? TodoStatus.selesai : TodoStatus.belumDikerjakan;
  }
}
