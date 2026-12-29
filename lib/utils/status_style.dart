import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/todo_model.dart';

/// Warna dan ikon yang konsisten untuk setiap status tugas.
class StatusStyle {
  const StatusStyle._();

  static Color color(String status) {
    switch (TodoStatus.normalize(status)) {
      case TodoStatus.sedangDikerjakan:
        return AppColors.primary;
      case TodoStatus.selesai:
        return AppColors.success;
      case TodoStatus.belumDikerjakan:
      default:
        return const Color(0xFF7A7F87);
    }
  }

  static Color background(String status) {
    switch (TodoStatus.normalize(status)) {
      case TodoStatus.sedangDikerjakan:
        return AppColors.softPink;
      case TodoStatus.selesai:
        return const Color(0xFFE7F7EE);
      case TodoStatus.belumDikerjakan:
      default:
        return const Color(0xFFF0F1F3);
    }
  }

  static IconData icon(String status) {
    switch (TodoStatus.normalize(status)) {
      case TodoStatus.sedangDikerjakan:
        return Icons.play_circle_outline_rounded;
      case TodoStatus.selesai:
        return Icons.check_circle_outline_rounded;
      case TodoStatus.belumDikerjakan:
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }
}
