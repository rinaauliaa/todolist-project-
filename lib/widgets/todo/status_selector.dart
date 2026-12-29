import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/utils/status_style.dart';

/// Kontrol pemilihan status yang dipakai pada form tambah/edit tugas.
class StatusSelector extends StatelessWidget {
  const StatusSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TodoStatus.values
          .where((status) => status != TodoStatus.selesai)
          .map((status) {
            final selected = TodoStatus.normalize(value) == status;
            final color = StatusStyle.color(status);
            return ChoiceChip(
              selected: selected,
              selectedColor: StatusStyle.background(status),
              backgroundColor: Colors.white,
              side: BorderSide(color: selected ? color : AppColors.border),
              avatar: Icon(
                StatusStyle.icon(status),
                size: 17,
                color: selected ? color : AppColors.secondaryText,
              ),
              label: Text(
                TodoStatus.label(status),
                style: TextStyle(
                  color: selected ? color : AppColors.secondaryText,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              onSelected: (_) => onChanged(status),
            );
          })
          .toList(),
    );
  }
}
