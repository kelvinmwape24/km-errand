import 'package:flutter/material.dart';
import '../../domain/pricing.dart';
import '../../data/models/errand_model.dart';
import '../../data/repositories/errand_repository.dart';

class CreateErrandScreen extends StatefulWidget {
  const CreateErrandScreen({super.key});
  @override State<CreateErrandScreen> createState() => _State();
}
class _State extends State<CreateErrandScreen> {
  RouteType route = RouteType.campusToTown;
  ParcelSize size = ParcelSize.small;
  bool usePhoto = false;
  final listCtrl = TextEditingController();
  final pickupCtrl = TextEditingController(text: 'Main Campus, Kabwe');
  final dropoffCtrl = TextEditingController(text: 'Main Campus, Kabwe - Room / Hostel');

  double get fee => Pricing.fee(route, size);
  String get routeName => route == RouteType.campusToTown ? 'Main Campus <-> Kabwe Town' : route == RouteType.insideCampus ? 'Inside Campus -> Shops Across' : 'Lusaka -> Main Campus';

  Future<void> submit() async {
    if (listCtrl.text.trim().isEmpty && !usePhoto) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Type your list OR take photo of budget')));
      return;
    }
    final now = DateTime.now().toIso8601String();
    await ErrandRepository().create(Errand(
      studentId: 1, title: routeName, description: listCtrl.text.trim(),
      pickup: pickupCtrl.text, dropoff: dropoffCtrl.text,
      fee: fee < 0 ? 0 : fee, status: 'open', createdAt: now, updatedAt: now,
      route: route.name, size: size.name, budgetType: usePhoto ? 'photo' : 'typed',
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sent to Kelvin! He will check ShopRite / Kabwe prices and confirm.')));
    Navigator.pop(context);
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Errand')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Where?', style: TextStyle(fontWeight: FontWeight.bold)),
        RadioListTile(value: RouteType.campusToTown, groupValue: route, onChanged: (v) => setState(() => route = v!), title: const Text('Main Campus <-> Kabwe Town - K35 small / K50 large')),
        RadioListTile(value: RouteType.insideCampus, groupValue: route, onChanged: (v) => setState(() => route = v!), title: const Text('Inside Campus -> Shops Across - K15')),
        RadioListTile(value: RouteType.lusakaToCampus, groupValue: route, onChanged: (v) => setState(() => route = v!), title: const Text('Lusaka -> Main Campus - K60 small / K90 large')),
        const SizedBox(height: 12),
        const Text('Parcel size?', style: TextStyle(fontWeight: FontWeight.bold)),
        SegmentedButton<ParcelSize>(segments: const [ButtonSegment(value: ParcelSize.small, label: Text('Small')), ButtonSegment(value: ParcelSize.large, label: Text('Large')), ButtonSegment(value: ParcelSize.extraLarge, label: Text('Extra Large'))], selected: {size}, onSelectionChanged: (s) => setState(() => size = s.first)),
        const SizedBox(height: 12),
        TextField(controller: pickupCtrl, decoration: const InputDecoration(labelText: 'Pickup')),
        TextField(controller: dropoffCtrl, decoration: const InputDecoration(labelText: 'Deliver to (Hostel / Room / GPS note)')),
        const SizedBox(height: 12),
        SwitchListTile(value: usePhoto, onChanged: (v) => setState(() => usePhoto = v), title: const Text('I will send photo of written budget')),
        if (!usePhoto) TextField(controller: listCtrl, maxLines: 6, decoration: const InputDecoration(labelText: 'Type your shopping list + budget', hintText: 'e.g. Rice 5kg, Cooking oil 2L, Sugar 2kg...')),
        if (usePhoto) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Photo picker comes next step (image_picker). For now type list or send photo on WhatsApp to Kelvin 0772662225.'))),
        const SizedBox(height: 16),
        Card(color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Text('Delivery fee: ${Pricing.label(fee)}\n$routeName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 12),
        FilledButton(onPressed: submit, child: const Text('Send to Kelvin')),
        TextButton(onPressed: () {}, child: const Text('Need help? Call Kelvin 0772662225')),
      ]),
    );
  }
}
