import '../db/database_helper.dart';
import '../models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
class UserRepository {
  final _db = DatabaseHelper.instance;
  Future<int> register(AppUser u) async {
    final db = await _db.db;
    final existing = await db.query('users', where: 'phone = ?', whereArgs: [u.phone]);
    if (existing.isNotEmpty) {
      final id = existing.first['id'] as int;
      await db.update('users', u.toMap()..remove('id'), where: 'id = ?', whereArgs: [id]);
      await _saveCurrent(id);
      return id;
    }
    final id = await db.insert('users', u.toMap()..remove('id'));
    await _saveCurrent(id);
    return id;
  }
  Future<void> _saveCurrent(int id) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('current_user_id', id);
  }
  Future<int?> currentUserId() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt('current_user_id');
  }
  Future<AppUser?> currentUser() async {
    final id = await currentUserId();
    if (id == null) return null;
    final db = await _db.db;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }
  Future<List<AppUser>> allStudents() async {
    final db = await _db.db;
    final rows = await db.query('users', orderBy: 'created_at DESC');
    return rows.map(AppUser.fromMap).toList();
  }
}
