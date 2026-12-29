import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/utils/duration_formatter.dart';
import 'package:todolist_flutter/utils/status_style.dart';

import 'status_badge.dart';

class TodoCard extends StatelessWidget {
  const TodoCard({
    super.key,
    required this.todo,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onChangeStatus,
    required this.onToggleDone,
    this.busy = false,
  });

  final TodoModel todo;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onChangeStatus;
  final ValueChanged<bool> onToggleDone;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final status = TodoStatus.normalize(todo.status);
    final accent = StatusStyle.color(status);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.fromLTRB(14, 16, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkText.withValues(alpha: .05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Checkbox(
                      value: todo.isDone,
                      onChanged: busy || todo.isDone
                          ? null
                          : (value) => onToggleDone(value ?? false),
                      activeColor: AppColors.success,
                      checkColor: Colors.white,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        todo.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          decoration: todo.isDone
                              ? TextDecoration.lineThrough
                              : null,
                          color: todo.isDone
                              ? AppColors.secondaryText
                              : AppColors.darkText,
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    enabled: !busy,
                    tooltip: 'Menu tugas',
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.secondaryText,
                    ),
                    onSelected: (value) {
                      if (value == 'detail') onTap();
                      if (value == 'status') onChangeStatus();
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'detail',
                        child: _MenuItem(
                          icon: Icons.visibility_outlined,
                          label: 'Detail Tugas',
                        ),
                      ),
                      if (!todo.isDone)
                        const PopupMenuItem(
                          value: 'status',
                          child: _MenuItem(
                            icon: Icons.sync_rounded,
                            label: 'Ubah Status',
                          ),
                        ),
                      if (!todo.isDone)
                        const PopupMenuItem(
                          value: 'edit',
                          child: _MenuItem(
                            icon: Icons.edit_outlined,
                            label: 'Edit Tugas',
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: _MenuItem(
                          icon: Icons.delete_outline_rounded,
                          label: 'Hapus Tugas',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (todo.deskripsi?.trim().isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(left: 38, right: 4, top: 2),
                  child: Text(
                    todo.deskripsi!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 38),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      status: status,
                      compact: true,
                      onTap: busy || todo.isDone ? null : onChangeStatus,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Durasi: ${DurationFormatter.format(todo.durasi)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: AppColors.secondaryText),
      const SizedBox(width: 10),
      Text(label),
    ],
  );
}
