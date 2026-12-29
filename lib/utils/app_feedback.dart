import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/todo_model.dart';
import 'status_style.dart';

/// Menampilkan notifikasi berhasil dengan gaya yang konsisten.
void showSuccessMessage(BuildContext context, String message) {
  _showMessage(context, message, success: true);
}

/// Menampilkan notifikasi gagal dengan gaya yang konsisten.
void showErrorMessage(BuildContext context, String message) {
  _showMessage(context, message, success: false);
}

void _showMessage(
  BuildContext context,
  String message, {
  required bool success,
}) {
  final color = success ? AppColors.success : AppColors.danger;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(
              success
                  ? Icons.check_circle_rounded
                  : Icons.error_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

/// Dialog konfirmasi umum dengan desain yang konsisten.
Future<bool> showAppConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  String cancelLabel = 'Batal',
  String confirmLabel = 'Ya',
  IconData icon = Icons.help_outline_rounded,
  bool destructive = false,
}) async {
  final accent = destructive ? AppColors.danger : AppColors.primary;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      icon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: .12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: accent, size: 28),
      ),
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.darkText,
        ),
      ),
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.secondaryText, height: 1.45),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          style: TextButton.styleFrom(foregroundColor: AppColors.secondaryText),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

Future<bool> showDeleteConfirmation(
  BuildContext context, {
  required String judul,
}) => showAppConfirmation(
  context,
  title: 'Hapus Tugas',
  message:
      'Apakah kamu yakin ingin menghapus tugas "$judul"? Tindakan ini tidak dapat dibatalkan.',
  confirmLabel: 'Ya, Hapus',
  icon: Icons.delete_outline_rounded,
  destructive: true,
);

Future<bool> showLogoutConfirmation(BuildContext context) =>
    showAppConfirmation(
      context,
      title: 'Keluar dari Akun',
      message: 'Apakah kamu yakin ingin keluar dari akun?',
      confirmLabel: 'Ya, Keluar',
      icon: Icons.logout_rounded,
      destructive: true,
    );

/// Dialog konfirmasi hapus akun. Mengembalikan password yang diketik,
/// atau null bila pengguna membatalkan.
Future<String?> showDeleteAccountConfirmation(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final controller = TextEditingController();
  bool obscure = true;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    final password = controller.text.trim();
    if (password.isEmpty) return;
    Navigator.pop(context, password);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    icon: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: .12),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.delete_forever_rounded,
        color: AppColors.danger,
        size: 28,
      ),
    ),
    title: const Text(
      'Hapus Akun',
      textAlign: TextAlign.center,
      style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkText),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Akun dan seluruh tugasmu akan dihapus secara permanen. '
            'Masukkan password untuk mengonfirmasi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText, height: 1.45),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            obscureText: obscure,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Masukkan password akun',
              suffixIcon: IconButton(
                tooltip: obscure
                    ? 'Tampilkan password'
                    : 'Sembunyikan password',
                onPressed: () => setState(() => obscure = !obscure),
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    actionsAlignment: MainAxisAlignment.center,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        style: TextButton.styleFrom(foregroundColor: AppColors.secondaryText),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: submit,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text('Ya, Hapus Akun'),
      ),
    ],
  );
}

Future<bool> showStatusChangeConfirmation(
  BuildContext context,
  String status,
) => showAppConfirmation(
  context,
  title: 'Ubah Status Tugas',
  message:
      'Apakah kamu yakin ingin mengubah status tugas menjadi ${TodoStatus.label(status)}?',
  confirmLabel: 'Ya, Ubah',
  icon: Icons.sync_rounded,
);

/// Menampilkan pilihan status dalam bottom sheet.
Future<String?> showStatusPicker(
  BuildContext context,
  String currentStatus,
) => showModalBottomSheet<String>(
  context: context,
  backgroundColor: Colors.white,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (sheetContext) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Status Tugas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Status akan langsung disimpan ke server.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ...TodoStatus.values
              .where((status) => status != TodoStatus.selesai)
              .map((status) {
                final selected = status == currentStatus;
                final color = StatusStyle.color(status);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: selected
                        ? StatusStyle.background(status)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => Navigator.pop(sheetContext, status),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? color : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(StatusStyle.icon(status), color: color),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                TodoStatus.label(status),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: selected ? color : AppColors.darkText,
                                ),
                              ),
                            ),
                            if (selected)
                              Icon(Icons.check_circle_rounded, color: color),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
        ],
      ),
    ),
  ),
);

/// Alur pilih status lalu konfirmasi. Mengembalikan status baru atau null.
Future<String?> pickAndConfirmStatus(
  BuildContext context,
  String currentStatus,
) async {
  final selected = await showStatusPicker(context, currentStatus);
  if (selected == null || selected == currentStatus) return null;
  if (!context.mounted) return null;
  final confirmed = await showStatusChangeConfirmation(context, selected);
  return confirmed ? selected : null;
}
