import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/app_user.dart';

class LocalAuthService {
  static const _usersKey = 'demo_users';
  static const _sessionKey = 'demo_session';
  final SharedPreferences prefs;
  final _uuid = const Uuid();

  LocalAuthService(this.prefs);

  List<Map<String, dynamic>> _readUsers() {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _writeUsers(List<Map<String, dynamic>> users) async {
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  AppUser? currentUser() {
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return AppUser(id: m['id'], fullName: m['full_name'], email: m['email']);
  }

  Future<AppUser> signUp({required String name, required String email, required String password}) async {
    final users = _readUsers();
    final exists = users.any((u) => (u['email'] as String).toLowerCase() == email.toLowerCase());
    if (exists) {
      throw Exception('An account with this email already exists.');
    }
    final user = {
      'id': _uuid.v4(),
      'full_name': name,
      'email': email,
      'password': password,
    };
    users.add(user);
    await _writeUsers(users);
    await prefs.setString(_sessionKey, jsonEncode(user));
    return AppUser(id: user['id'] as String, fullName: name, email: email);
  }

  Future<AppUser> signIn({required String email, required String password}) async {
    final users = _readUsers();
    final match = users.where((u) =>
        (u['email'] as String).toLowerCase() == email.toLowerCase() && u['password'] == password);
    if (match.isEmpty) {
      throw Exception('Invalid email or password.');
    }
    final u = match.first;
    await prefs.setString(_sessionKey, jsonEncode(u));
    return AppUser(id: u['id'] as String, fullName: u['full_name'] as String, email: u['email'] as String);
  }

  Future<void> signOut() async {
    await prefs.remove(_sessionKey);
  }
}
