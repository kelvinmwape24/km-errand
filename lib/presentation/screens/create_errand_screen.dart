import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/pricing.dart';
import '../../data/models/errand_model.dart';
import '../../data/repositories/errand_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../domain/contact.dart';

class CreateErrandScreen extends StatefulWidget {
  const CreateErrandScreen({super.key});
  @override State<CreateErrandScreen> createState() => _State();
}
class _State extends State<CreateErrandScreen> {
  RouteType route = RouteType.campusToTown;
  ParcelSize size = ParcelSize.small;
  bool usePhoto = false;
  String? photoPath;
  String gpsText = 'GPS not captured yet';
  double? lat, lng;
  final listCtrl = TextEditingController();
  final pickupCtrl = TextEditingController(text: 'Main Campus, Kabwe');
  final dropoffCtrl = TextEditingController(text: 'Main Campus, Kabwe - Room / Hostel');
  double get fee => Pricing.fee(route, size);
  String get routeName => route == RouteType.campusToTown ? 'Main Campus <-> Kabwe Town' : route == RouteType.insideCampus ? 'Inside Campus -> Shops Across' : 'Lusaka -> Main Campus';

  Future<void> pickPhoto() async {
    final img = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70);
    if (img != null) setState(() => photoPath = img.path);
  }
  Future<void> getGps() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      setState(() => gpsText = 'GPS permission denied - type hostel / room instead');
      return;
    }
    final pos = await Geolocator.getCurrentPosition();
    setState(() { lat = pos.latitude; lng = pos.longitude; gpsText = 'GPS: ${lat!.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}'; });
  }
  Future<void> submit() async {
    if (!usePhoto && listCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Type your list OR take photo of budget')));
      return;
    }
    if (usePhoto && photoPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Take photo of written budget first')));
      return;
    }
    final now = DateTime.now().toIso8601String();
    await ErrandRepository().create(Errand(
      studentId: (await UserRepository().currentUserId()) ?? 1, title: routeName, description: usePhoto ? 'Photo budget: $photoPath' : listCtrl.text.trim(),
      pickup: pickupCtrl.text, dropoff: dropoffCtrl.text,
      fee: fee < 0 ? 0 : fee, status: 'open', createdAt: now, updatedAt: now,
      route: route.name, size: size.name, budgetType: usePhoto ? 'photo' : 'typed',
      budgetPhotoPath: photoPath, lat: lat, lng: lng,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sent to Kelvin! Opening WhatsApp...')));
    await Contact.whatsapp(Contact.errandMessage(route: routeName, size: size.name, list: usePhoto ? 'Photo budget attached in app' : listCtrl.text.trim(), dropoff: dropoffCtrl.text, fee: fee));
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
        TextField(controller: dropoffCtrl, decoration: const InputDecoration(labelText: 'Deliver to (Hostel / Room)')),
        ListTile(leading: const Icon(Icons.location_on), title: Text(gpsText), trailing: TextButton(onPressed: getGps, child: const Text('Get GPS'))),
        const SizedBox(height: 12),
        SwitchListTile(value: usePhoto, onChanged: (v) => setState(() => usePhoto = v), title: const Text('Send photo of written budget')),
        if (!usePhoto) TextField(controller: listCtrl, maxLines: 6, decoration: const InputDecoration(labelText: 'Type your shopping list + budget', hintText: 'e.g. Rice 5kg, Cooking oil 2L, Sugar 2kg...')),
        if (usePhoto) Column(children: [
          if (photoPath != null) Image.file(File(photoPath!), height: 200),
          FilledButton.tonal(onPressed: pickPhoto, child: Text(photoPath == null ? 'Take Photo of Budget' : 'Retake Photo')),
        ]),
        const SizedBox(height: 16),
        Card(color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Text('Delivery fee: ${Pricing.label(fee)}\n$routeName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 12),
        FilledButton(onPressed: submit, child: const Text('Send to Kelvin')),
        TextButton(onPressed: () {}, child: const Text('Need help? Call Kelvin 0772662225')),
      ]),
    );
  }
}
