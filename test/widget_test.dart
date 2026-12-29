import 'package:flutter_test/flutter_test.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/utils/date_formatter.dart';
import 'package:todolist_flutter/utils/duration_formatter.dart';

void main() {
  group('TodoModel', () {
    test('membaca jadwal, durasi, dan status dari API', () {
      final todo = TodoModel.fromJson({
        'id': 10,
        'user_id': 2,
        'judul': 'Belajar Flutter',
        'deskripsi': 'Mengerjakan latihan',
        'tanggal_mulai': '2026-12-09',
        'tanggal_selesai': '2026-12-10',
        'jam_mulai': '08:00:00',
        'jam_selesai': '10:30',
        'status': 'sedang_dikerjakan',
        'is_done': 0,
        'durasi_menit': 1590,
      });

      expect(todo.id, 10);
      expect(todo.userId, 2);
      expect(todo.status, TodoStatus.sedangDikerjakan);
      expect(todo.tanggalMulai, '2026-12-09');
      expect(todo.tanggalSelesai, '2026-12-10');
      expect(todo.jamMulai, '08:00');
      expect(todo.jamSelesai, '10:30');
      expect(todo.durasi, const Duration(hours: 26, minutes: 30));
      expect(todo.isDone, isFalse);
    });

    test('kompatibel dengan data lama yang hanya memiliki is_done', () {
      final todo = TodoModel.fromJson({
        'id': 1,
        'user_id': 1,
        'judul': 'Tugas lama',
        'is_done': 1,
      });

      expect(todo.status, TodoStatus.selesai);
      expect(todo.isDone, isTrue);
      expect(todo.jamMulai, isNull);
      expect(todo.durasi, isNull);
    });

    test('kompatibel dengan field jadwal versi lama', () {
      final todo = TodoModel.fromJson({
        'id': 2,
        'user_id': 1,
        'judul': 'Tugas lama',
        'tanggal': '2026-12-08',
        'waktu_mulai': '9:05:00',
        'waktu_selesai': '10:00',
        'is_done': 0,
      });

      expect(todo.tanggalMulai, '2026-12-08');
      expect(todo.tanggalSelesai, '2026-12-08');
      expect(todo.jamMulai, '09:05');
      expect(todo.jamSelesai, '10:00');
      expect(todo.status, TodoStatus.belumDikerjakan);
      expect(todo.isDone, isFalse);
    });

    test('menolak status di luar tiga status yang ditentukan', () {
      final todo = TodoModel.fromJson({
        'judul': 'Status tidak dikenal',
        'status': 'PENDING',
        'is_done': 0,
      });

      expect(todo.status, TodoStatus.belumDikerjakan);
    });
  });

  group('DateFormatter', () {
    test('menampilkan waktu 24 jam', () {
      expect(DateFormatter.formatTime('08:00'), '08:00');
      expect(DateFormatter.formatTime('9:05:00'), '09:05');
      expect(DateFormatter.formatTime(null), 'Belum diatur');
    });

    test('menampilkan rentang waktu', () {
      expect(DateFormatter.formatTimeRange('08:00', '10:30'), '08:00 - 10:30');
      expect(DateFormatter.formatTimeRange(null, null), 'Belum diatur');
    });

    test('menampilkan tanggal dalam format Indonesia', () {
      expect(DateFormatter.format('2026-12-09'), '9 Desember 2026');
      expect(DateFormatter.format(null), 'Belum diatur');
      expect(
        DateFormatter.formatDate(DateTime(2026, 12, 10)),
        '10 Desember 2026',
      );
    });
  });

  group('DurationFormatter', () {
    test('menampilkan durasi yang mudah dibaca', () {
      expect(DurationFormatter.format(const Duration(minutes: 30)), '30 menit');
      expect(
        DurationFormatter.format(const Duration(hours: 2, minutes: 30)),
        '2 jam 30 menit',
      );
      expect(
        DurationFormatter.format(const Duration(hours: 26, minutes: 30)),
        '1 hari 2 jam 30 menit',
      );
      expect(DurationFormatter.format(null), 'Belum diatur');
    });
  });
}
