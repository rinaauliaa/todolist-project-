import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../models/todo_model.dart';
import '../utils/photo_mime.dart';
import 'auth_service.dart';
import 'storage_service.dart';

class TodoService {
  TodoService({StorageService? storage})
    : _storage = storage ?? StorageService();
  final StorageService _storage;

  Future<List<TodoModel>> getTodos() async {
    final data = await _request('GET', '/api/todos');
    return ((data['data'] as List<dynamic>? ?? []))
        .map((e) => TodoModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TodoModel> getTodo(int id) async {
    final data = await _request('GET', '/api/todos/$id');
    return TodoModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<TodoModel> create({
    required String judul,
    required String deskripsi,
    required String tanggalMulai,
    required String tanggalSelesai,
    required String jamMulai,
    required String jamSelesai,
    String status = TodoStatus.belumDikerjakan,
    XFile? foto,
  }) async {
    final fields = {
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal_mulai': tanggalMulai,
      'tanggal_selesai': tanggalSelesai,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'status': status,
    };

    final data = foto == null
        ? await _request('POST', '/api/todos', body: fields)
        : await _multipart('POST', '/api/todos', fields: fields, foto: foto);
    return TodoModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<TodoModel> update(
    TodoModel todo, {
    XFile? foto,
    bool hapusFoto = false,
  }) async {
    final fields = {
      'judul': todo.judul,
      'deskripsi': todo.deskripsi ?? '',
      'tanggal_mulai': todo.tanggalMulai ?? '',
      'tanggal_selesai': todo.tanggalSelesai ?? '',
      'jam_mulai': todo.jamMulai ?? '',
      'jam_selesai': todo.jamSelesai ?? '',
      'status': todo.status,
    };

    final data = (foto != null || hapusFoto)
        ? await _multipart(
            'PUT',
            '/api/todos/${todo.id}',
            fields: fields,
            foto: foto,
            hapusFoto: hapusFoto,
          )
        : await _request('PUT', '/api/todos/${todo.id}', body: fields);
    return TodoModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<TodoModel> updateStatus(int id, String status) async {
    try {
      final data = await _request(
        'PATCH',
        '/api/todos/$id/status',
        body: {'status': status},
      );
      return TodoModel.fromJson(data['data'] as Map<String, dynamic>);
    } on ApiException catch (error) {
      if ((error.statusCode != 404 && error.statusCode != 405) ||
          error.message != 'Respons server tidak valid.') {
        rethrow;
      }
    }

    // Older backend versions expose status changes through the todo update route.
    final data = await _request(
      'PUT',
      '/api/todos/$id',
      body: {'status': status, 'is_done': status == TodoStatus.selesai},
    );
    return TodoModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await _request('DELETE', '/api/todos/$id');
  }

  Future<String?> _token() async {
    final token = await _storage.getToken();
    if (token == null) {
      throw const ApiException(
        'Sesi login tidak ditemukan. Silakan masuk kembali.',
        401,
      );
    }
    return token;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _token();
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    try {
      late http.Response response;
      if (method == 'GET') {
        response = await http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 20));
      } else if (method == 'POST') {
        response = await http
            .post(
              uri,
              headers: {...headers, 'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 20));
      } else if (method == 'PUT') {
        response = await http
            .put(
              uri,
              headers: {...headers, 'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 20));
      } else if (method == 'PATCH') {
        response = await http
            .patch(
              uri,
              headers: {...headers, 'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 20));
      } else {
        response = await http
            .delete(uri, headers: headers)
            .timeout(const Duration(seconds: 20));
      }

      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Permintaan melebihi batas waktu. Silakan coba lagi.',
        0,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        0,
      );
    } on FormatException {
      throw const ApiException('Respons server tidak valid.', 0);
    } catch (_) {
      throw const ApiException('Terjadi kesalahan. Silakan coba lagi.', 0);
    }
  }

  Future<Map<String, dynamic>> _multipart(
    String method,
    String path, {
    Map<String, String> fields = const {},
    XFile? foto,
    bool hapusFoto = false,
  }) async {
    final token = await _token();
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    try {
      final request = http.MultipartRequest(method, uri);
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';
      request.fields.addAll(fields);
      if (hapusFoto) request.fields['hapus_foto'] = '1';
      if (foto != null) {
        final mimeType = photoMimeType(foto.path, mimeType: foto.mimeType);
        request.files.add(
          await http.MultipartFile.fromPath(
            'foto',
            foto.path,
            contentType: MediaType.parse(mimeType),
          ),
        );
      }

      final streamed = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Unggah foto melebihi batas waktu. Silakan coba lagi.',
        0,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        0,
      );
    } on FormatException {
      throw const ApiException('Respons server tidak valid.', 0);
    } catch (_) {
      throw const ApiException('Gagal mengunggah foto. Silakan coba lagi.', 0);
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    late Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw ApiException('Respons server tidak valid.', response.statusCode);
    }
    if (response.statusCode == 401) {
      _storage.clear();
    }
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw ApiException(
        '${data['message'] ?? 'Permintaan gagal'}',
        response.statusCode,
      );
    }
    return data;
  }
}
