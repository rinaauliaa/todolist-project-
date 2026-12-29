import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist_flutter/config/api_config.dart';
import 'package:todolist_flutter/config/app_theme.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/screens/todo/add_todo_screen.dart';
import 'package:todolist_flutter/utils/photo_mime.dart';
import 'package:todolist_flutter/widgets/todo/todo_photo_field.dart';

void main() {
  test('model tugas membaca path foto dari API', () {
    final todo = TodoModel.fromJson({
      'id': 7,
      'user_id': 2,
      'judul': 'Tugas berfoto',
      'deskripsi': 'Deskripsi',
      'status': 'belum_dikerjakan',
      'foto': '/uploads/123-foto.png',
    });

    expect(todo.foto, '/uploads/123-foto.png');
    expect(
      ApiConfig.resolveFileUrl(todo.foto),
      'http://10.0.2.2:3000/uploads/123-foto.png',
    );
  });

  test('resolveFileUrl menerima path relatif, absolut, dan kosong', () {
    expect(ApiConfig.resolveFileUrl(null), isNull);
    expect(ApiConfig.resolveFileUrl('   '), isNull);
    expect(
      ApiConfig.resolveFileUrl('/uploads/a.png'),
      'http://10.0.2.2:3000/uploads/a.png',
    );
    expect(
      ApiConfig.resolveFileUrl('uploads/a.png'),
      'http://10.0.2.2:3000/uploads/a.png',
    );
    expect(
      ApiConfig.resolveFileUrl('https://contoh.com/a.png'),
      'https://contoh.com/a.png',
    );
  });

  test('MIME foto ditentukan dari ekstensi agar diterima backend', () {
    expect(photoMimeType('/cache/foto.jpg'), 'image/jpeg');
    expect(photoMimeType('/cache/foto.PNG'), 'image/png');
    expect(photoMimeType('/cache/foto.webp'), 'image/webp');
    expect(photoMimeType('/cache/foto.heic'), 'image/heic');
    expect(photoMimeType('/cache/foto'), 'image/jpeg');
    expect(
      photoMimeType('/cache/foto.bin', mimeType: 'image/gif'),
      'image/gif',
    );
  });

  testWidgets('bagian foto menampilkan tombol galeri dan kamera', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var galeri = 0;
    var kamera = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TodoPhotoField(
              fotoBaru: null,
              fotoLama: null,
              onPickGallery: () => galeri++,
              onPickCamera: () => kamera++,
              onRemove: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Foto Tugas (Opsional)'), findsOneWidget);
    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    expect(find.text('Ambil Foto'), findsOneWidget);
    expect(find.text('Belum ada foto dipilih'), findsOneWidget);
    expect(find.text('Hapus Foto'), findsNothing);

    await tester.tap(find.text('Pilih dari Galeri'));
    await tester.tap(find.text('Ambil Foto'));
    expect(galeri, 1);
    expect(kamera, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pilihan foto tampil sebelum jadwal pada form tambah tugas', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const AddTodoScreen()),
    );

    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    expect(find.text('Ambil Foto'), findsOneWidget);
    expect(find.text('Foto Tugas (Opsional)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
