import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user_model.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  const ApiException(this.message, this.statusCode);
  final String message;
  final int statusCode;
  @override
  String toString() => message;
}

class AuthService {
  AuthService({StorageService? storage})
    : _storage = storage ?? StorageService();
  final StorageService _storage;
  Future<UserModel> login(String email, String password) async {
    final data = await _post('/api/auth/login', {
      'email': email,
      'password': password,
    });
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _storage.saveSession('${data['token']}', user);
    return user;
  }

  Future<void> register(String nama, String email, String password) async {
    await _post('/api/auth/register', {
      'nama': nama,
      'email': email,
      'password': password,
    });
  }

  /// Menghapus akun beserta seluruh tugas milik pengguna.
  /// Password diperlukan sebagai konfirmasi terakhir.
  Future<void> deleteAccount(String password) async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi tidak ditemukan. Silakan login ulang.',
        401,
      );
    }

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/api/auth/account'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'password': password}),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw ApiException(
        '${data['message'] ?? 'Permintaan gagal'}',
        response.statusCode,
      );
    }

    await _storage.clear();
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          data['success'] != true) {
        throw ApiException(
          '${data['message'] ?? 'Permintaan gagal'}',
          response.statusCode,
        );
      }
      return data;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons. Periksa koneksi ke laptop dan coba lagi.',
        0,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Pastikan HP dan laptop satu jaringan Wi-Fi.',
        0,
      );
    } on FormatException {
      throw const ApiException('Respons server tidak valid.', 0);
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa IP/API dan koneksi Wi-Fi.',
        0,
      );
    }
  }
}
