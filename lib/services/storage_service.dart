import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class StorageService {
  static const _tokenKey = 'token', _userKey = 'user';
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();
  Future<void> saveSession(String token, UserModel user) async {
    final p = await _prefs;
    await p.setString(_tokenKey, token);
    await p.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<String?> getToken() async => (await _prefs).getString(_tokenKey);
  Future<UserModel?> getUser() async {
    final raw = (await _prefs).getString(_userKey);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> clear() async {
    final p = await _prefs;
    await p.remove(_tokenKey);
    await p.remove(_userKey);
  }
}
