import 'package:flutter/material.dart';
import '../../data/models/price_item.dart';
import '../../data/repositories/price_repository.dart';

class PriceListScreen extends StatefulWidget {
  final bool isAdmin;
  const PriceListScreen({super.key, this.isAdmin = false});
  @override State<PriceListScreen> createState() => _State();
}
class _State extends State<PriceListScreen> {
  final repo = PriceRepository();
  List<PriceItem> items = [];
  String q = '';
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { items = await repo.all(); setState(() {}); }
  List<PriceItem> get filtered => items.where((e) => e.name.toLowerCase().contains(q.toLowerCase()) || e.shop.toLowerCase().contains(q.toLowerCase())).toList();

  Future<void> _edit([PriceItem? old]) async {
    final name = TextEditingController(text: old?.name ?? '');
    final shop = TextEditingController(text: old?.shop ?? 'ShopRite Kabwe');
    final unit = TextEditingController(text: old?.unit ?? '');
    final price = TextEditingController(text: old?.price.toStringAsFixed(0) ?? '');
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: Text(old == null ? 'Add Item' : 'Edit Item'), content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: shop, decoration: const InputDecoration(labelText: 'Shop')),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Item')),
      TextField(controller: unit, decoration: const InputDecoration(labelText: 'Unit e.g. 5kg')),
      TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price K')),
    ]), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save'))]));
    if (ok == true) {
      await repo.upsert(PriceItem(id: old?.id, shop: shop.text, name: name.text, unit: unit.text, price: double.tryParse(price.text) ?? 0, available: old?.available ?? true));
      _load();
    }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kabwe Prices - ShopRite & Town')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search rice, oil, sugar...', border: OutlineInputBorder()))),
        Expanded(child: ListView.builder(itemCount: filtered.length, itemBuilder: (_, i) {
          final e = filtered[i];
          return ListTile(title: Text('${e.name} (${e.unit})'), subtitle: Text(e.shop), trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('K${e.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (!e.available) const Padding(padding: EdgeInsets.only(left: 6), child: Chip(label: Text('Out'))),
            if (widget.isAdmin) IconButton(icon: const Icon(Icons.edit), onPressed: () => _edit(e)),
            if (widget.isAdmin) IconButton(icon: Icon(e.available ? Icons.toggle_on : Icons.toggle_off), onPressed: () async { await repo.toggle(e); _load(); }),
          ]));
        })),
      ]),
      floatingActionButton: widget.isAdmin ? FloatingActionButton(onPressed: () => _edit(), child: const Icon(Icons.add)) : null,
    );
  }
}
