import 'package:mime/mime.dart';

/// Menentukan MIME foto yang dikirim ke backend.
///
/// `MultipartFile.fromPath` dari package http tidak menebak MIME dan memakai
/// `application/octet-stream` bila tidak diisi. Backend membutuhkan MIME
/// gambar agar unggahan diterima.
String photoMimeType(String path, {String? mimeType}) {
  final detected = mimeType?.trim().toLowerCase();
  if (detected != null && detected.startsWith('image/')) return detected;

  final fromPath = lookupMimeType(path);
  if (fromPath != null && fromPath.startsWith('image/')) return fromPath;

  final lower = path.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.gif')) return 'image/gif';
  if (lower.endsWith('.bmp')) return 'image/bmp';
  if (lower.endsWith('.heic') || lower.endsWith('.heif')) return 'image/heic';
  return 'image/jpeg';
}
