import '../db/database_helper.dart';
import '../models/price_item.dart';
class PriceRepository {
  final _db = DatabaseHelper.instance;
  Future<List<PriceItem>> all() async {
    final db = await _db.db;
    var rows = await db.query('prices', orderBy: 'shop, name');
    if (rows.isEmpty) { await _seed(); rows = await db.query('prices', orderBy: 'shop, name'); }
    return rows.map(PriceItem.fromMap).toList();
  }
  Future<void> _seed() async {
    final db = await _db.db;
    final seed = [
      PriceItem(shop: 'ShopRite Kabwe', name: 'Rice', unit: '5kg', price: 185),
      PriceItem(shop: 'ShopRite Kabwe', name: 'Cooking Oil', unit: '2L', price: 145),
      PriceItem(shop: 'ShopRite Kabwe', name: 'Sugar', unit: '2kg', price: 68),
      PriceItem(shop: 'ShopRite Kabwe', name: 'Mealie Meal', unit: '10kg', price: 210),
      PriceItem(shop: 'ShopRite Kabwe', name: 'Chicken', unit: '1kg', price: 65),
      PriceItem(shop: 'Kabwe Town Market', name: 'Tomatoes', unit: '1kg', price: 20),
      PriceItem(shop: 'Kabwe Town Market', name: 'Onions', unit: '1kg', price: 25),
      PriceItem(shop: 'Pharmacy Kabwe', name: 'Paracetamol', unit: 'pack', price: 35),
    ];
    for (final s in seed) await db.insert('prices', s.toMap()..remove('id'));
  }
  Future<void> upsert(PriceItem p) async {
    final db = await _db.db;
    if (p.id == null) await db.insert('prices', p.toMap()..remove('id'));
    else await db.update('prices', p.toMap()..remove('id'), where: 'id = ?', whereArgs: [p.id]);
  }
  Future<void> toggle(PriceItem p) async {
    final db = await _db.db;
    await db.update('prices', {'available': p.available ? 0 : 1}, where: 'id = ?', whereArgs: [p.id]);
  }
}
