import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todolist_flutter/config/app_theme.dart';
import 'package:todolist_flutter/screens/auth/login_screen.dart';
import 'package:todolist_flutter/screens/auth/register_screen.dart';

void main() {
  testWidgets('halaman masuk tampil di layar Android kecil', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
    );

    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('judul header login tidak tertutup ilustrasi', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
    );

    final title = tester.getRect(
      find.text('Beri ruang untuk\nhari yang lebih baik.'),
    );
    final subtitle = tester.getRect(
      find.text('Langkah kecil, tertata dengan indah.'),
    );
    final illustration = tester.getRect(find.text('PROGRES'));

    expect(title.overlaps(illustration), isFalse);
    expect(subtitle.overlaps(illustration), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('halaman daftar tampil di layar Android kecil', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const RegisterScreen()),
    );

    expect(find.text('Buat Akun'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
