class PriceItem {
  final int? id;
  final String shop, name, unit;
  final double price;
  final bool available;
  PriceItem({this.id, required this.shop, required this.name, required this.unit, required this.price, this.available = true});
  Map<String, dynamic> toMap() => {'id': id, 'shop': shop, 'name': name, 'unit': unit, 'price': price, 'available': available ? 1 : 0};
  factory PriceItem.fromMap(Map<String, dynamic> m) => PriceItem(id: m['id'] as int?, shop: m['shop'] as String, name: m['name'] as String, unit: m['unit'] as String, price: (m['price'] as num).toDouble(), available: (m['available'] as int) == 1);
}
