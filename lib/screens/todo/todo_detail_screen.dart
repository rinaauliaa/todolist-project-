import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/api_config.dart';
import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/services/todo_service.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';
import 'package:todolist_flutter/utils/date_formatter.dart';
import 'package:todolist_flutter/utils/duration_formatter.dart';
import 'package:todolist_flutter/utils/status_style.dart';
import 'package:todolist_flutter/widgets/todo/status_badge.dart';
import 'package:todolist_flutter/screens/todo/edit_todo_screen.dart';

class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({super.key, required this.todo});

  final TodoModel todo;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  final service = TodoService();
  late TodoModel todo = widget.todo;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final latest = await service.getTodo(widget.todo.id);
      if (mounted) setState(() => todo = latest);
    } catch (_) {
      // Data dari daftar tetap ditampilkan bila detail gagal dimuat.
    }
  }

  Future<void> _applyStatus(String target, {bool confirm = true}) async {
    // Status tugas yang sudah selesai dikunci.
    if (todo.isDone) return;

    final normalized = TodoStatus.normalize(target);
    if (normalized == TodoStatus.normalize(todo.status)) return;

    if (confirm) {
      final confirmed = await showStatusChangeConfirmation(context, normalized);
      if (!confirmed || !mounted) return;
    }

    setState(() => busy = true);
    try {
      final updated = await service.updateStatus(todo.id, normalized);
      if (!mounted) return;
      setState(() => todo = updated);
      showSuccessMessage(context, 'Status tugas berhasil diperbarui.');
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _changeStatus() async {
    final selected = await pickAndConfirmStatus(context, todo.status);
    if (selected == null || !mounted) return;
    await _applyStatus(selected, confirm: false);
  }

  Future<void> _toggleDone(bool done) => _applyStatus(
    done ? TodoStatus.selesai : TodoStatus.belumDikerjakan,
    confirm: done,
  );

  Future<void> _edit() async {
    if (todo.isDone) return;

    final updated = await Navigator.push<TodoModel>(
      context,
      MaterialPageRoute(builder: (_) => EditTodoScreen(todo: todo)),
    );
    if (updated != null && mounted) {
      setState(() => todo = updated);
      showSuccessMessage(context, 'Tugas berhasil diperbarui.');
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDeleteConfirmation(context, judul: todo.judul);
    if (!confirmed || !mounted) return;

    setState(() => busy = true);
    try {
      await service.delete(todo.id);
      if (!mounted) return;
      showSuccessMessage(context, 'Tugas berhasil dihapus.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _showPhotoPreview(String fotoUrl) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .82),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              minScale: .8,
              maxScale: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  fotoUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 180,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: .55),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tugas')),
      body: body(),
    );
  }

  Widget body() {
    final status = TodoStatus.normalize(todo.status);
    final statusColor = StatusStyle.color(status);
    final fotoUrl = ApiConfig.resolveFileUrl(todo.foto);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, StatusStyle.background(status)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: statusColor.withValues(alpha: .25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: todo.isDone,
                    onChanged: busy || todo.isDone
                        ? null
                        : (value) => _toggleDone(value ?? false),
                    activeColor: AppColors.success,
                    checkColor: Colors.white,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  Text(
                    todo.isDone ? 'Tugas selesai' : 'Tandai selesai',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const Spacer(),
                  StatusBadge(
                    status: status,
                    onTap: busy || todo.isDone ? null : _changeStatus,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                todo.judul,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                  decoration: todo.isDone ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                todo.deskripsi?.trim().isNotEmpty == true
                    ? todo.deskripsi!
                    : 'Tidak ada deskripsi.',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        if (fotoUrl != null) ...[
          const SizedBox(height: 18),
          const Text(
            'Foto Tugas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _showPhotoPreview(fotoUrl),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: double.infinity,
                height: 200,
                child: Image.network(
                  fotoUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) => progress == null
                      ? child
                      : const ColoredBox(
                          color: AppColors.softPink,
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.softPink,
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.mutedRose,
                          size: 30,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Foto tidak dapat dimuat.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Informasi Tugas',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Tanggal Mulai',
                  value: DateFormatter.format(todo.tanggalMulai),
                ),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Jam Mulai',
                  value: DateFormatter.formatTime(todo.jamMulai),
                ),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  icon: Icons.event_available_outlined,
                  label: 'Tanggal Selesai',
                  value: DateFormatter.format(todo.tanggalSelesai),
                ),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  icon: Icons.schedule_outlined,
                  label: 'Jam Selesai',
                  value: DateFormatter.formatTime(todo.jamSelesai),
                ),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  icon: Icons.timelapse_rounded,
                  label: 'Durasi Pengerjaan',
                  value: DurationFormatter.format(todo.durasi),
                ),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  icon: Icons.flag_outlined,
                  label: 'Status',
                  value: TodoStatus.label(status),
                ),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  icon: Icons.history_rounded,
                  label: 'Dibuat Pada',
                  value: DateFormatter.format(todo.createdAt),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: busy || todo.isDone ? null : _changeStatus,
          icon: Icon(todo.isDone ? Icons.lock_rounded : Icons.sync_rounded),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          label: Text(
            todo.isDone ? 'Status Terkunci (Selesai)' : 'Ubah Status Tugas',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        if (!todo.isDone)
          FilledButton.icon(
            onPressed: busy ? null : _edit,
            icon: const Icon(Icons.edit_outlined),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            label: const Text(
              'Edit Tugas',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: busy ? null : _delete,
          icon: const Icon(Icons.delete_outline_rounded),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.danger,
            minimumSize: const Size.fromHeight(46),
          ),
          label: const Text(
            'Hapus Tugas',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.softPink,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
