import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/services/storage_service.dart';
import 'package:todolist_flutter/services/todo_service.dart';
import 'package:todolist_flutter/screens/auth/login_screen.dart';
import 'package:todolist_flutter/screens/todo/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final storage = StorageService();
    final token = await storage.getToken();
    if (token != null) {
      try {
        await TodoService(storage: storage).getTodos();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
          return;
        }
      } catch (_) {
        await storage.clear();
      }
    }
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: body());
  }

  Widget body() => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.task_alt_rounded, color: AppColors.primary, size: 70),
        SizedBox(height: 12),
        Text(
          'PinkTask',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Memuat...',
          style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
        ),
        SizedBox(height: 12),
        SizedBox(
          height: 20,
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ],
    ),
  );
}
