import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/api_config.dart';
import 'package:todolist_flutter/config/app_colors.dart';

/// Bagian form untuk memilih, melihat pratinjau, dan menghapus foto tugas.
class TodoPhotoField extends StatelessWidget {
  const TodoPhotoField({
    super.key,
    required this.fotoBaru,
    required this.fotoLama,
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onRemove,
    this.enabled = true,
  });

  /// Foto yang baru dipilih dari galeri/kamera.
  final XFile? fotoBaru;

  /// Path foto lama dari server (dipertahankan saat edit).
  final String? fotoLama;

  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final VoidCallback onRemove;
  final bool enabled;

  bool get _hasPhoto => fotoBaru != null || (fotoLama?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.photo_camera_back_outlined,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foto Tugas (Opsional)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pilih dari galeri atau ambil foto baru.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Preview(fotoBaru: fotoBaru, fotoLama: fotoLama),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: enabled ? onPickGallery : null,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                style: _buttonStyle,
                label: const Text('Pilih dari Galeri'),
              ),
              OutlinedButton.icon(
                onPressed: enabled ? onPickCamera : null,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                style: _buttonStyle,
                label: const Text('Ambil Foto'),
              ),
            ],
          ),
          if (_hasPhoto && enabled) ...[
            const SizedBox(height: 2),
            TextButton.icon(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              label: const Text(
                'Hapus Foto',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ButtonStyle get _buttonStyle => OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    side: const BorderSide(color: AppColors.pastelPink),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}

class _Preview extends StatelessWidget {
  const _Preview({required this.fotoBaru, required this.fotoLama});

  final XFile? fotoBaru;
  final String? fotoLama;

  @override
  Widget build(BuildContext context) {
    final newPhoto = fotoBaru;
    final oldUrl = ApiConfig.resolveFileUrl(fotoLama);

    if (newPhoto == null && oldUrl == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32,
              color: AppColors.mutedRose,
            ),
            SizedBox(height: 6),
            Text(
              'Belum ada foto dipilih',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: double.infinity,
        height: 180,
        child: newPhoto != null
            ? Image.file(
                File(newPhoto.path),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _BrokenPhoto(
                  message: 'Foto tidak dapat ditampilkan.',
                ),
              )
            : Image.network(
                oldUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : const _PhotoLoading(),
                errorBuilder: (_, _, _) =>
                    const _BrokenPhoto(message: 'Foto tidak dapat dimuat.'),
              ),
      ),
    );
  }
}

class _PhotoLoading extends StatelessWidget {
  const _PhotoLoading();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.background,
    child: Center(
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}

class _BrokenPhoto extends StatelessWidget {
  const _BrokenPhoto({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.broken_image_outlined,
            color: AppColors.mutedRose,
            size: 30,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    ),
  );
}
