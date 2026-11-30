import 'dart:convert';

import 'package:collabo/data/models/user.dart';
import 'package:collabo/data/services/storage_service.dart';

/// Keeps the mock accounts (one per phone number) and who is signed in, so
/// stay-logged-in can be tested. Mock mode only.
class MockUserStore {
  MockUserStore(this._storage);

  static const String _usersKey = 'mock_users';
  static const String _currentKey = 'mock_current_phone';

  final KeyValueStorage _storage;

  Future<Map<String, User>> _readAll() async {
    final raw = await _storage.read(_usersKey);
    if (raw == null || raw.isEmpty) return <String, User>{};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (phone, json) => MapEntry(phone, User.fromJson(json as Map<String, dynamic>)),
    );
  }

  Future<void> _writeAll(Map<String, User> users) {
    final encoded = users.map((phone, user) => MapEntry(phone, user.toJson()));
    return _storage.write(_usersKey, jsonEncode(encoded));
  }

  Future<List<User>> allUsers() async => (await _readAll()).values.toList();

  Future<User?> findByPhone(String phone) async => (await _readAll())[phone];

  Future<void> save(User user) async {
    final users = await _readAll();
    users[user.phoneNumber] = user;
    await _writeAll(users);
  }

  Future<void> remove(String phone) async {
    final users = await _readAll();
    users.remove(phone);
    await _writeAll(users);
  }

  Future<void> setCurrent(String? phone) async {
    if (phone == null) {
      await _storage.delete(_currentKey);
    } else {
      await _storage.write(_currentKey, phone);
    }
  }

  Future<User?> currentUser() async {
    final phone = await _storage.read(_currentKey);
    if (phone == null) return null;
    return findByPhone(phone);
  }
}
