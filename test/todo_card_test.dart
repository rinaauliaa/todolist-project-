import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist_flutter/config/app_theme.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/screens/todo/add_todo_screen.dart';
import 'package:todolist_flutter/screens/todo/edit_todo_screen.dart';
import 'package:todolist_flutter/widgets/todo/todo_card.dart';

void main() {
  final sample = TodoModel(
    id: 1,
    userId: 1,
    judul: 'Mengerjakan laporan PKL',
    deskripsi: 'Menyelesaikan laporan kegiatan minggu ini',
    tanggalMulai: '2026-12-09',
    tanggalSelesai: '2026-12-10',
    jamMulai: '08:00',
    jamSelesai: '10:30',
    status: TodoStatus.sedangDikerjakan,
  );

  testWidgets('kartu tugas menampilkan ringkasan tugas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: TodoCard(
                todo: sample,
                onTap: () {},
                onEdit: () {},
                onDelete: () {},
                onChangeStatus: () {},
                onToggleDone: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Mengerjakan laporan PKL'), findsOneWidget);
    expect(
      find.text('Menyelesaikan laporan kegiatan minggu ini'),
      findsOneWidget,
    );
    expect(find.text('Durasi: 1 hari 2 jam 30 menit'), findsOneWidget);
    expect(find.text('Sedang Dikerjakan'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Hapus'), findsNothing);
    // Jadwal lengkap hanya tampil di halaman detail.
    expect(find.text('Tanggal Mulai'), findsNothing);
    expect(find.text('Tanggal Selesai'), findsNothing);
    expect(find.text('Jam Mulai'), findsNothing);
    expect(find.text('Jam Selesai'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tombol edit dan hapus ada di menu titik tiga', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: TodoCard(
            todo: sample,
            onTap: () {},
            onEdit: () {},
            onDelete: () {},
            onChangeStatus: () {},
            onToggleDone: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Edit Tugas'), findsOneWidget);
    expect(find.text('Hapus Tugas'), findsOneWidget);
  });

  testWidgets('centang tugas mengirim status selesai', (tester) async {
    bool? value;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: TodoCard(
            todo: sample.copyWith(status: TodoStatus.belumDikerjakan),
            onTap: () {},
            onEdit: () {},
            onDelete: () {},
            onChangeStatus: () {},
            onToggleDone: (done) => value = done,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(value, isTrue);
  });

  testWidgets('tugas selesai terkunci: centang dan status tidak bisa diubah', (
    tester,
  ) async {
    bool? value;
    var statusChanged = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: TodoCard(
            todo: sample.copyWith(status: TodoStatus.selesai),
            onTap: () {},
            onEdit: () {},
            onDelete: () {},
            onChangeStatus: () => statusChanged = true,
            onToggleDone: (done) => value = done,
          ),
        ),
      ),
    );

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.onChanged, isNull);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(value, isNull);

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(statusChanged, isFalse);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Status'), findsNothing);
    expect(find.text('Edit Tugas'), findsNothing);
    expect(find.text('Hapus Tugas'), findsOneWidget);
  });

  testWidgets('form tambah tugas dapat ditampilkan pada layar Android kecil', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const AddTodoScreen()),
    );

    expect(find.text('Tambah Tugas'), findsOneWidget);
    expect(find.text('Foto Tugas (Opsional)'), findsOneWidget);
    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    expect(find.text('Ambil Foto'), findsOneWidget);
    expect(find.text('Belum ada foto dipilih'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    for (final label in [
      'Tanggal Mulai',
      'Jam Mulai',
      'Tanggal Selesai',
      'Jam Selesai',
      'Status Tugas',
      'Belum Dikerjakan',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        220,
        scrollable: scrollable,
      );
      expect(find.text(label), findsOneWidget);
    }

    // Selesai tidak boleh dipilih dari form; hanya lewat centang.
    expect(find.text('Selesai'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('form edit tugas selesai menampilkan status terkunci', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: EditTodoScreen(todo: sample.copyWith(status: TodoStatus.selesai)),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.textContaining('Status terkunci'), findsOneWidget);
    expect(find.text('Belum Dikerjakan'), findsNothing);
    expect(find.text('Sedang Dikerjakan'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
