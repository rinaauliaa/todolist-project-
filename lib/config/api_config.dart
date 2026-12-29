class ApiConfig {
  // Override saat menjalankan emulator:
  // flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.18.120:3000',
  );

  /// Mengubah path foto dari API menjadi URL lengkap yang bisa dimuat.
  static String? resolveFileUrl(String? path) {
    final value = path?.trim();
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    return value.startsWith('/') ? '$baseUrl$value' : '$baseUrl/$value';
  }
}
