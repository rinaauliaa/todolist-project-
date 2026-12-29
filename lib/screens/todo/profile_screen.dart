import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/services/auth_service.dart';
import 'package:todolist_flutter/services/storage_service.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';
import 'package:todolist_flutter/screens/auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool deleting = false;

  Future<void> logout() async {
    await StorageService().clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> confirmLogout() async {
    final confirmed = await showLogoutConfirmation(context);
    if (confirmed && mounted) await logout();
  }

  Future<void> deleteAccount() async {
    final password = await showDeleteAccountConfirmation(context);
    if (password == null || !mounted) return;

    setState(() => deleting = true);
    try {
      await AuthService().deleteAccount(password);
      if (!mounted) return;
      showSuccessMessage(context, 'Akun berhasil dihapus.');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: body(),
    );
  }

  Widget body() => FutureBuilder(
    future: StorageService().getUser(),
    builder: (context, snap) {
      final user = snap.data;
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.softPink,
              child: Text(
                (user?.nama.isNotEmpty == true ? user!.nama[0] : 'P')
                    .toUpperCase(),
                style: const TextStyle(
                  fontSize: 32,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              user?.nama ?? 'Pengguna PinkTask',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(
              user?.email ?? '',
              style: const TextStyle(color: AppColors.secondaryText),
            ),
          ),
          const SizedBox(height: 30),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.email_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Email'),
              subtitle: Text(user?.email ?? '-'),
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: deleting ? null : confirmLogout,
            icon: const Icon(Icons.logout, color: AppColors.danger),
            label: const Text(
              'Keluar',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.danger),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),
          const Text(
            'Zona Berbahaya',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Menghapus akun akan menghapus seluruh tugasmu secara permanen '
            'dan tidak dapat dibatalkan.',
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.secondaryText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: deleting ? null : deleteAccount,
            icon: deleting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.delete_forever_rounded),
            label: Text(
              deleting ? 'Menghapus Akun...' : 'Hapus Akun',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      );
    },
  );
}
