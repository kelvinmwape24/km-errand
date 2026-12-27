import '../db/database_helper.dart';
import '../models/errand_model.dart';
class ErrandRepository {
  final _db = DatabaseHelper.instance;
  Future<int> create(Errand e) async {
    final db = await _db.db;
    final id = await db.insert('errands', e.toMap()..remove('id'));
    await db.insert('errand_events', {'errand_id': id, 'event': 'created', 'actor_id': e.studentId, 'created_at': e.createdAt});
    return id;
  }
  Future<List<Errand>> all() async {
    final db = await _db.db;
    final rows = await db.query('errands', orderBy: 'created_at DESC');
    return rows.map(Errand.fromMap).toList();
  }
  Future<List<Errand>> byStatus(String s) async {
    final db = await _db.db;
    final rows = await db.query('errands', where: 'status = ?', whereArgs: [s], orderBy: 'created_at DESC');
    return rows.map(Errand.fromMap).toList();
  }
  Future<void> updateStatus(int id, String status) async {
    final db = await _db.db;
    await db.update('errands', {'status': status, 'updated_at': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [id]);
  }
}
