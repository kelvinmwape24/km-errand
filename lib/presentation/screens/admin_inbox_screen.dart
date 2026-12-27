import 'package:flutter/material.dart';
import '../../data/models/errand_model.dart';
import '../../data/repositories/errand_repository.dart';

class AdminInboxScreen extends StatefulWidget {
  const AdminInboxScreen({super.key});
  @override State<AdminInboxScreen> createState() => _State();
}
class _State extends State<AdminInboxScreen> {
  final repo = ErrandRepository();
  List<Errand> items = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { items = await repo.all(); setState(() {}); }
  Future<void> _set(Errand e, String s) async { await repo.updateStatus(e.id!, s); _load(); }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Inbox - Kelvin')),
      body: items.isEmpty
        ? const Center(child: Text('No errands yet.\nStudents will appear here when they send a list / photo.'))
        : ListView.builder(itemCount: items.length, itemBuilder: (_, i) {
            final e = items[i];
            return Card(margin: const EdgeInsets.all(8), child: ListTile(
              title: Text('${e.title} - K${e.fee.toStringAsFixed(0)}'),
              subtitle: Text('${e.description}\nPickup: ${e.pickup}\nDeliver: ${e.dropoff}\nBudget: ${e.budgetType} | Size: ${e.size} | Status: ${e.status}'),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(onSelected: (s) => _set(e, s), itemBuilder: (_) => const [
                PopupMenuItem(value: 'accepted', child: Text('Accept')),
                PopupMenuItem(value: 'picked_up', child: Text('Picked up')),
                PopupMenuItem(value: 'delivered', child: Text('Delivered')),
                PopupMenuItem(value: 'cancelled', child: Text('Cancel')),
              ]),
            ));
          }),
    );
  }
}
