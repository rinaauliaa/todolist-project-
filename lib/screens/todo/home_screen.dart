import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/services/storage_service.dart';
import 'package:todolist_flutter/services/todo_service.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';
import 'package:todolist_flutter/utils/date_formatter.dart';
import 'package:todolist_flutter/utils/status_style.dart';
import 'package:todolist_flutter/widgets/common/empty_state.dart';
import 'package:todolist_flutter/widgets/common/loading_widget.dart';
import 'package:todolist_flutter/widgets/todo/todo_card.dart';
import 'package:todolist_flutter/screens/auth/login_screen.dart';
import 'package:todolist_flutter/screens/todo/add_todo_screen.dart';
import 'package:todolist_flutter/screens/todo/edit_todo_screen.dart';
import 'package:todolist_flutter/screens/todo/profile_screen.dart';
import 'package:todolist_flutter/screens/todo/todo_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = TodoService();
  final storage = StorageService();
  final searchController = TextEditingController();
  List<TodoModel> todos = [];
  final Set<int> busyIds = <int>{};
  bool loading = true;
  String filter = 'SEMUA';
  String query = '';
  int currentPage = 1;

  static const int pageSize = 10;

  static const filters = <String, String>{
    'SEMUA': 'Semua',
    TodoStatus.belumDikerjakan: 'Belum Dikerjakan',
    TodoStatus.sedangDikerjakan: 'Sedang Dikerjakan',
    TodoStatus.selesai: 'Selesai',
  };

  static const shortFilters = <String, String>{
    'SEMUA': 'Semua',
    TodoStatus.belumDikerjakan: 'Belum',
    TodoStatus.sedangDikerjakan: 'Sedang',
    TodoStatus.selesai: 'Selesai',
  };

  @override
  void initState() {
    super.initState();
    loadTodos();
    searchController.addListener(
      () => setState(() {
        query = searchController.text.toLowerCase();
        currentPage = 1;
      }),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadTodos() async {
    setState(() => loading = true);
    try {
      final result = await service.getTodos();
      if (mounted) {
        setState(() {
          todos = result;
          currentPage = 1;
        });
      }
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  List<TodoModel> get visible {
    Iterable<TodoModel> result = todos.where(
      (t) =>
          t.judul.toLowerCase().contains(query) ||
          (t.deskripsi ?? '').toLowerCase().contains(query),
    );
    if (filter != 'SEMUA') {
      result = result.where((t) => TodoStatus.normalize(t.status) == filter);
    }
    return result.toList();
  }

  int get pageCount => (visible.length / pageSize).ceil();

  List<TodoModel> get pagedVisible {
    final start = (currentPage - 1) * pageSize;
    if (start >= visible.length) return const [];
    final end = (start + pageSize).clamp(0, visible.length);
    return visible.sublist(start, end);
  }

  Future<void> _applyStatus(
    TodoModel todo,
    String target, {
    bool confirm = true,
  }) async {
    // Tugas yang sudah dicentang dikunci: status tidak bisa diubah
    // dan centang tidak bisa dibatalkan.
    if (todo.isDone) return;

    final normalizedTarget = TodoStatus.normalize(target);
    if (normalizedTarget == TodoStatus.normalize(todo.status)) return;

    if (confirm) {
      final confirmed = await showStatusChangeConfirmation(
        context,
        normalizedTarget,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => busyIds.add(todo.id));
    try {
      final updated = await service.updateStatus(todo.id, normalizedTarget);
      if (!mounted) return;
      setState(() {
        todos = todos.map((t) => t.id == updated.id ? updated : t).toList();
      });
      showSuccessMessage(context, 'Status tugas berhasil diperbarui.');
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busyIds.remove(todo.id));
    }
  }

  Future<void> changeStatus(TodoModel todo) async {
    final selected = await pickAndConfirmStatus(context, todo.status);
    if (selected == null || !mounted) return;
    await _applyStatus(todo, selected, confirm: false);
  }

  Future<void> toggleDone(TodoModel todo, bool done) => _applyStatus(
    todo,
    done ? TodoStatus.selesai : TodoStatus.belumDikerjakan,
    confirm: done,
  );

  Future<void> deleteTodo(TodoModel todo) async {
    final confirmed = await showDeleteConfirmation(context, judul: todo.judul);
    if (!confirmed || !mounted) return;

    setState(() => busyIds.add(todo.id));
    try {
      await service.delete(todo.id);
      if (!mounted) return;
      setState(() {
        todos.removeWhere((t) => t.id == todo.id);
        final totalPages = pageCount;
        if (currentPage > totalPages) {
          currentPage = totalPages == 0 ? 1 : totalPages;
        }
      });
      showSuccessMessage(context, 'Tugas berhasil dihapus.');
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busyIds.remove(todo.id));
    }
  }

  Future<void> logout() async {
    await storage.clear();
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

  Future<void> openAdd() async {
    final created = await Navigator.push<TodoModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddTodoScreen()),
    );
    if (created != null && mounted) {
      setState(() => todos.insert(0, created));
      showSuccessMessage(context, 'Tugas berhasil ditambahkan.');
    }
  }

  Future<void> openEdit(TodoModel todo) async {
    if (todo.isDone) return;

    final updated = await Navigator.push<TodoModel>(
      context,
      MaterialPageRoute(builder: (_) => EditTodoScreen(todo: todo)),
    );
    if (updated != null && mounted) {
      setState(
        () =>
            todos = todos.map((t) => t.id == updated.id ? updated : t).toList(),
      );
      showSuccessMessage(context, 'Tugas berhasil diperbarui.');
    }
  }

  Future<void> openDetail(TodoModel todo) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TodoDetailScreen(todo: todo)),
    );
    if (mounted) await loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    final done = todos.where((t) => t.isDone).length;
    final inProgress = todos
        .where((t) => t.status == TodoStatus.sedangDikerjakan)
        .length;
    final pending = todos
        .where((t) => t.status == TodoStatus.belumDikerjakan)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PinkTask',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            tooltip: 'Profil',
            icon: const Icon(Icons.person_outline_rounded),
          ),
          IconButton(
            onPressed: confirmLogout,
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: body(done: done, inProgress: inProgress, pending: pending),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Tambah Tugas',
        onPressed: openAdd,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget body({
    required int done,
    required int inProgress,
    required int pending,
  }) {
    return RefreshIndicator(
      onRefresh: loadTodos,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
        children: [
          FutureBuilder(
            future: storage.getUser(),
            builder: (_, snap) => Text(
              'Halo, ${snap.data?.nama ?? 'Pengguna'}',
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormatter.today(),
            style: const TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 18),
          _summary(done: done, inProgress: inProgress, pending: pending),
          const SizedBox(height: 20),
          TextField(
            controller: searchController,
            decoration: const InputDecoration(
              hintText: 'Cari tugas...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 14),
          _filterBar(
            total: todos.length,
            pending: pending,
            inProgress: inProgress,
            done: done,
          ),
          const SizedBox(height: 16),
          if (loading)
            const SizedBox(height: 260, child: LoadingWidget())
          else if (visible.isEmpty)
            SizedBox(
              height: 300,
              child: EmptyState(
                onAdd: openAdd,
                title: query.isNotEmpty
                    ? 'Tugas tidak ditemukan'
                    : filter == 'SEMUA'
                    ? 'Belum ada tugas'
                    : 'Tidak ada tugas ${filters[filter]!.toLowerCase()}',
                subtitle: query.isNotEmpty
                    ? 'Coba kata kunci lain atau ubah filter.'
                    : filter == 'SEMUA'
                    ? 'Tambahkan tugas pertamamu hari ini'
                    : 'Pilih filter lain untuk melihat tugas lainnya.',
              ),
            )
          else
            ...pagedVisible.map(
              (todo) => TodoCard(
                todo: todo,
                busy: busyIds.contains(todo.id),
                onTap: () => openDetail(todo),
                onToggleDone: (done) => toggleDone(todo, done),
                onChangeStatus: () => changeStatus(todo),
                onEdit: () => openEdit(todo),
                onDelete: () => deleteTodo(todo),
              ),
            ),
          if (pageCount > 1) ...[const SizedBox(height: 14), _pagination()],
        ],
      ),
    );
  }

  Widget _filterBar({
    required int total,
    required int pending,
    required int inProgress,
    required int done,
  }) {
    final counts = <String, int>{
      'SEMUA': total,
      TodoStatus.belumDikerjakan: pending,
      TodoStatus.sedangDikerjakan: inProgress,
      TodoStatus.selesai: done,
    };

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: filters.keys.map((key) {
          final selected = filter == key;
          final isStatus = key != 'SEMUA';
          final color = isStatus ? StatusStyle.color(key) : AppColors.primary;
          final background = isStatus
              ? StatusStyle.background(key)
              : AppColors.softPink;
          return Expanded(
            child: Tooltip(
              message: filters[key]!,
              child: Material(
                color: selected ? background : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => setState(() {
                    filter = key;
                    currentPage = 1;
                  }),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${counts[key]}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: selected ? color : AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          shortFilters[key]!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: selected ? color : AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _pagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: currentPage > 1
              ? () => setState(() => currentPage--)
              : null,
          tooltip: 'Halaman sebelumnya',
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(
          'Halaman $currentPage dari $pageCount',
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          onPressed: currentPage < pageCount
              ? () => setState(() => currentPage++)
              : null,
          tooltip: 'Halaman berikutnya',
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Widget _summary({
    required int done,
    required int inProgress,
    required int pending,
  }) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.softPink, Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Progres Tugas',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              _summaryLine('Selesai', done, AppColors.success),
              _summaryLine('Sedang Dikerjakan', inProgress, AppColors.primary),
              _summaryLine(
                'Belum Dikerjakan',
                pending,
                AppColors.secondaryText,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 62,
          height: 62,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: CircularProgressIndicator(
                  value: todos.isEmpty ? 0 : done / todos.length,
                  backgroundColor: Colors.white,
                  color: AppColors.primary,
                  strokeWidth: 7,
                ),
              ),
              Text(
                '${todos.isEmpty ? 0 : (done / todos.length * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _summaryLine(String label, int total, Color color) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text(
      '$label: $total tugas',
      style: TextStyle(
        fontSize: 12.5,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
