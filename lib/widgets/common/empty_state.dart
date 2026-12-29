import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.onAdd,
    this.title = 'Belum ada tugas',
    this.subtitle = 'Tambahkan tugas pertamamu hari ini',
  });

  final VoidCallback onAdd;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: AppColors.softPink,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.checklist_rounded,
            color: AppColors.primary,
            size: 44,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Tugas'),
        ),
      ],
    ),
  );
}
