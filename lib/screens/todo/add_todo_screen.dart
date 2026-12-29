import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/models/todo_model.dart';
import 'package:todolist_flutter/services/todo_service.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';
import 'package:todolist_flutter/utils/date_formatter.dart';
import 'package:todolist_flutter/utils/duration_formatter.dart';
import 'package:todolist_flutter/widgets/common/custom_button.dart';
import 'package:todolist_flutter/widgets/common/custom_text_field.dart';
import 'package:todolist_flutter/widgets/todo/status_selector.dart';
import 'package:todolist_flutter/widgets/todo/todo_photo_field.dart';

class AddTodoScreen extends StatefulWidget {
  const AddTodoScreen({super.key});

  @override
  State<AddTodoScreen> createState() => _AddTodoScreenState();
}

class _AddTodoScreenState extends State<AddTodoScreen> {
  final title = TextEditingController();
  final description = TextEditingController();
  late DateTime startDate = DateTime.now();
  late DateTime endDate = DateTime.now();
  TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 9, minute: 0);
  String status = TodoStatus.belumDikerjakan;
  bool loading = false;
  final ImagePicker _picker = ImagePicker();
  XFile? _foto;

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  String get startTimeValue => _formatTime(startTime);
  String get endTimeValue => _formatTime(endTime);

  DateTime get _startDateTime => _combine(startDate, startTime);
  DateTime get _endDateTime => _combine(endDate, endTime);

  Future<void> save() async {
    if (title.text.trim().isEmpty) {
      showErrorMessage(context, 'Judul tugas wajib diisi.');
      return;
    }
    if (description.text.trim().isEmpty) {
      showErrorMessage(context, 'Deskripsi tugas wajib diisi.');
      return;
    }
    if (_endDateTime.isBefore(_startDateTime)) {
      showErrorMessage(
        context,
        'Waktu selesai tidak boleh lebih awal daripada waktu mulai.',
      );
      return;
    }

    setState(() => loading = true);
    try {
      final todo = await TodoService().create(
        judul: title.text.trim(),
        deskripsi: description.text.trim(),
        tanggalMulai: _formatDate(startDate),
        tanggalSelesai: _formatDate(endDate),
        jamMulai: startTimeValue,
        jamSelesai: endTimeValue,
        status: status,
        foto: _foto,
      );
      if (mounted) Navigator.pop(context, todo);
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pickFoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked != null && mounted) setState(() => _foto = picked);
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Gagal memilih foto. Silakan coba lagi.');
      }
    }
  }

  Future<void> chooseDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: isStart ? 'Pilih Tanggal Mulai' : 'Pilih Tanggal Selesai',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      locale: const Locale('id'),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        startDate = picked;
        if (endDate.isBefore(startDate)) endDate = startDate;
      } else {
        endDate = picked;
      }
    });
  }

  Future<void> chooseTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? startTime : endTime,
      helpText: isStart ? 'Pilih Jam Mulai' : 'Pilih Jam Selesai',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        startTime = picked;
      } else {
        endTime = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tugas')),
      body: body(),
    );
  }

  Widget body() {
    final duration = _endDateTime.difference(_startDateTime);
    final validDuration = !duration.isNegative;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        _IntroCard(),
        const SizedBox(height: 20),
        const _SectionTitle('Informasi Tugas'),
        const SizedBox(height: 10),
        CustomTextField(
          controller: title,
          label: 'Judul Tugas',
          hint: 'Contoh: Belajar Flutter',
        ),
        const SizedBox(height: 14),
        CustomTextField(
          controller: description,
          label: 'Deskripsi',
          hint: 'Tuliskan detail tugas yang ingin dikerjakan...',
          maxLines: 4,
        ),
        const SizedBox(height: 22),
        TodoPhotoField(
          fotoBaru: _foto,
          fotoLama: null,
          onPickGallery: () => pickFoto(ImageSource.gallery),
          onPickCamera: () => pickFoto(ImageSource.camera),
          onRemove: () => setState(() => _foto = null),
        ),
        const SizedBox(height: 22),
        const _SectionTitle('Jadwal Pengerjaan'),
        const SizedBox(height: 10),
        _PickerField(
          icon: Icons.calendar_today_outlined,
          label: 'Tanggal Mulai',
          value: DateFormatter.formatDate(startDate),
          onTap: () => chooseDate(isStart: true),
        ),
        const SizedBox(height: 12),
        _PickerField(
          icon: Icons.schedule_rounded,
          label: 'Jam Mulai',
          value: startTimeValue,
          onTap: () => chooseTime(isStart: true),
        ),
        const SizedBox(height: 12),
        _PickerField(
          icon: Icons.event_available_outlined,
          label: 'Tanggal Selesai',
          value: DateFormatter.formatDate(endDate),
          onTap: () => chooseDate(isStart: false),
        ),
        const SizedBox(height: 12),
        _PickerField(
          icon: Icons.schedule_outlined,
          label: 'Jam Selesai',
          value: endTimeValue,
          onTap: () => chooseTime(isStart: false),
        ),
        const SizedBox(height: 8),
        const Text(
          'Gunakan format waktu 24 jam (HH:mm).',
          style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
        ),
        const SizedBox(height: 14),
        _DurationPreview(
          duration: validDuration ? duration : null,
          invalid: !validDuration,
        ),
        const SizedBox(height: 22),
        const _SectionTitle('Status Tugas'),
        const SizedBox(height: 10),
        StatusSelector(
          value: status,
          onChanged: (value) => setState(() => status = value),
        ),
        const SizedBox(height: 28),
        CustomButton(label: 'Simpan Tugas', onPressed: save, loading: loading),
      ],
    );
  }
}

class _IntroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.softPink, Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.add_task_rounded,
            color: AppColors.primary,
            size: 25,
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rencanakan tugasmu',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 3),
              Text(
                'Isi jadwal agar durasi tugas dihitung otomatis.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
  );
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.mutedRose,
            ),
          ],
        ),
      ),
    ),
  );
}

class _DurationPreview extends StatelessWidget {
  const _DurationPreview({required this.duration, required this.invalid});

  final Duration? duration;
  final bool invalid;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: invalid ? const Color(0xFFFFF0F0) : AppColors.softPink,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: invalid
            ? AppColors.danger.withValues(alpha: .4)
            : AppColors.border,
      ),
    ),
    child: Row(
      children: [
        Icon(
          invalid ? Icons.error_outline_rounded : Icons.timelapse_rounded,
          color: invalid ? AppColors.danger : AppColors.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            invalid
                ? 'Waktu selesai tidak boleh lebih awal daripada waktu mulai.'
                : 'Durasi: ${DurationFormatter.format(duration)}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: invalid ? AppColors.danger : AppColors.darkText,
            ),
          ),
        ),
      ],
    ),
  );
}

DateTime _combine(DateTime date, TimeOfDay time) =>
    DateTime(date.year, date.month, date.day, time.hour, time.minute);

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String _formatTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
