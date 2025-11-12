import '../models/user.dart';
import 'db_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();

  Future<User?> login(String username, String password) async {
    final user = await DBService.instance.getUser(username, password);
    if (user != null) {
      await _storage.write(key: 'user_id', value: user.id.toString());
    }
    return user;
  }

  Future<User?> signUp(String username, String password) async {
    final existing = await DBService.instance.getUserByUsername(username);
    if (existing != null) return null;
    final user = User(username: username, password: password);
    int id = await DBService.instance.insertUser(user);
    final created = await DBService.instance.getUserByUsername(username);
    if (created != null) {
      await _storage.write(key: 'user_id', value: created.id.toString());
      return created;
    }
    return null;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'user_id');
  }

  Future<int?> getCurrentUserId() async {
    final idStr = await _storage.read(key: 'user_id');
    if (idStr == null) return null;
    return int.tryParse(idStr);
  }
}




