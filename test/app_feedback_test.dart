import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';

void main() {
  testWidgets('dialog hapus tugas bisa dibatalkan', (tester) async {
    var result = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDeleteConfirmation(
                  context,
                  judul: 'Tugas Penting',
                );
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Tugas'), findsOneWidget);
    expect(find.textContaining('Tugas Penting'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('dialog hapus tugas mengembalikan konfirmasi', (tester) async {
    var result = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDeleteConfirmation(
                  context,
                  judul: 'Tugas Penting',
                );
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, Hapus'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('dialog ubah status memakai nama status Indonesia', (
    tester,
  ) async {
    var result = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showStatusChangeConfirmation(
                  context,
                  TodoStatus.selesai,
                );
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Ubah Status Tugas'), findsOneWidget);
    expect(find.textContaining('Selesai'), findsOneWidget);
    expect(find.text('Ya, Ubah'), findsOneWidget);

    await tester.tap(find.text('Ya, Ubah'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('dialog keluar memakai teks konfirmasi yang diminta', (
    tester,
  ) async {
    var result = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showLogoutConfirmation(context);
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();

    expect(
      find.text('Apakah kamu yakin ingin keluar dari akun?'),
      findsOneWidget,
    );
    expect(find.text('Ya, Keluar'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('dialog hapus akun meminta password', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDeleteAccountConfirmation(context);
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Akun'), findsOneWidget);
    expect(find.textContaining('permanen'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    // Password kosong tidak boleh menutup dialog.
    await tester.tap(find.text('Ya, Hapus Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Akun'), findsOneWidget);
    expect(result, isNull);

    await tester.enterText(find.byType(TextField), 'rahasia123');
    await tester.tap(find.text('Ya, Hapus Akun'));
    await tester.pumpAndSettle();
    expect(result, 'rahasia123');
  });

  testWidgets('dialog hapus akun bisa dibatalkan', (tester) async {
    String? result = 'awal';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDeleteAccountConfirmation(context);
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('pemilih status mengembalikan status yang dipilih', (
    tester,
  ) async {
    var picked = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                picked =
                    await showStatusPicker(
                      context,
                      TodoStatus.belumDikerjakan,
                    ) ??
                    '';
              },
              child: const Text('Buka Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Status Tugas'), findsOneWidget);
    expect(find.text('Belum Dikerjakan'), findsOneWidget);
    expect(find.text('Sedang Dikerjakan'), findsOneWidget);
    // Status selesai hanya lewat centang, bukan dari pemilih status.
    expect(find.text('Selesai'), findsNothing);

    await tester.tap(find.text('Sedang Dikerjakan'));
    await tester.pumpAndSettle();
    expect(picked, TodoStatus.sedangDikerjakan);
  });
}
