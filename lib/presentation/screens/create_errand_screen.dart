import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/pricing.dart';
import '../../data/models/errand_model.dart';
import '../../data/repositories/errand_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/supabase_service.dart';
import 'admin_login_screen.dart';

class CreateErrandScreen extends StatefulWidget {
  const CreateErrandScreen({super.key});
  @override State<CreateErrandScreen> createState() => _State();
}
class _State extends State<CreateErrandScreen> {
  RouteType route = RouteType.campusToTown;
  ParcelSize size = ParcelSize.small;
  bool usePhoto = false;
  String? photoPath;
  String gpsText = 'GPS optional - we use Main Campus if GPS fails';
  double? lat, lng;
  bool sending = false;
  int _adminTaps = 0;
  DateTime _lastTap = DateTime.now();
  final listCtrl = TextEditingController();
  final pickupCtrl = TextEditingController(text: 'Main Campus, Kabwe');
  final dropoffCtrl = TextEditingController(text: 'Main Campus, Kabwe - Room / Hostel');
  double get fee => Pricing.fee(route, size);
  String get routeName => route == RouteType.campusToTown ? 'Main Campus <-> Kabwe Town' : route == RouteType.insideCampus ? 'Inside Campus -> Shops Across' : 'Lusaka -> Main Campus';

  Future<void> pickPhoto() async {
    try {
      final img = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70).timeout(const Duration(seconds: 30));
      if (img != null) setState(() => photoPath = img.path);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Camera failed: $e'))); }
  }
  Future<void> getGps() async {
    setState(() => gpsText = 'Getting GPS... go near window, 5 sec max...');
    try {
      bool service = await Geolocator.isLocationServiceEnabled().timeout(const Duration(seconds: 3));
      if (!service) { setState(() => gpsText = 'Location is OFF on phone - turn it ON, or just type hostel. Using Main Campus.'); return; }
      var perm = await Geolocator.checkPermission().timeout(const Duration(seconds: 3));
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission().timeout(const Duration(seconds: 10));
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) { setState(() => gpsText = 'GPS permission denied - type hostel / room instead. Still OK to send.'); return; }
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low).timeout(const Duration(seconds: 5));
      setState(() { lat = pos.latitude; lng = pos.longitude; gpsText = 'GPS: ${lat!.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}'; });
    } catch (e) { setState(() => gpsText = 'GPS failed ($e) - using Main Campus. Still OK to send.'); }
  }
  Future<void> submit() async {
    if (!usePhoto && listCtrl.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Type your list OR take photo of budget'))); return; }
    if (usePhoto && photoPath == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Take photo of written budget first'))); return; }
    if (sending) return;
    setState(() => sending = true);
    final listText = usePhoto ? 'Photo budget' : listCtrl.text.trim();
    final msg = 'KM Errand - NEW ERRAND\nRoute: $routeName\nSize: ${size.name}\nList:\n$listText\nPickup: ${pickupCtrl.text}\nDeliver to: ${dropoffCtrl.text}\nGPS: ${lat != null ? '$lat,$lng https://maps.google.com/?q=$lat,$lng' : 'Main Campus, Kabwe'}\nDelivery fee: K${fee < 0 ? 0 : fee}\nPlease confirm, Kelvin.';
    bool saved = false;
    try { await RemoteService.createErrand(title: routeName, description: listText, pickup: pickupCtrl.text, dropoff: dropoffCtrl.text, route: route.name, size: size.name, price: fee < 0 ? 0 : fee, budgetType: usePhoto ? 'photo' : 'typed').timeout(const Duration(seconds: 5)); saved = true; } catch (e) { debugPrint('Supabase fail: $e'); }
    try {
      final now = DateTime.now().toIso8601String();
      await ErrandRepository().create(Errand(studentId: (await UserRepository().currentUserId().timeout(const Duration(seconds: 3))) ?? 1, title: routeName, description: listText, pickup: pickupCtrl.text, dropoff: dropoffCtrl.text, fee: fee < 0 ? 0 : fee, status: 'open', createdAt: now, updatedAt: now, route: route.name, size: size.name, budgetType: usePhoto ? 'photo' : 'typed', budgetPhotoPath: photoPath, lat: lat, lng: lng)).timeout(const Duration(seconds: 5));
      saved = true;
    } catch (e) { debugPrint('Local save fail: $e'); }
    if (!mounted) return;
    setState(() => sending = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved ? 'Saved! Opening WhatsApp to Kelvin...' : 'Saved in WhatsApp only - opening WhatsApp...'), duration: const Duration(seconds: 3)));
    try {
      final u = Uri.parse('https://wa.me/260772662225?text=${Uri.encodeComponent(msg)}');
      await launchUrl(u, mode: LaunchMode.externalApplication);
    } catch (e) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('WhatsApp not opening - Call Kelvin 0772662225'))); }
    if (!mounted) return;
    showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Sent to Kelvin!'), content: Text('Your errand was sent.\n\n$listText\n\nKelvin will confirm on WhatsApp 0772662225'), actions: [TextButton(onPressed: () { Navigator.pop(context); listCtrl.clear(); setState(() { photoPath = null; }); }, child: const Text('OK - Send Another'))]));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: GestureDetector(onTap: () { final now = DateTime.now(); if (now.difference(_lastTap).inMilliseconds > 800) _adminTaps = 0; _lastTap = now; _adminTaps++; if (_adminTaps >= 5) { _adminTaps = 0; Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen(target: 'inbox'))); } }, child: const Text('New Errand')),),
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
        if (usePhoto) Column(children: [ if (photoPath != null) Image.file(File(photoPath!), height: 200), FilledButton.tonal(onPressed: pickPhoto, child: Text(photoPath == null ? 'Take Photo of Budget' : 'Retake Photo')) ]),
        const SizedBox(height: 16),
        Card(color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Text('Delivery fee: ${Pricing.label(fee)}\n$routeName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 12),
        FilledButton(onPressed: sending ? null : submit, child: Text(sending ? 'Sending...' : 'Send to Kelvin')),
        TextButton(onPressed: () async { final u = Uri.parse('tel:+260772662225'); try { await launchUrl(u); } catch (_) {} }, child: const Text('Need help? Call Kelvin 0772662225')),
      ]),
    );
  }
}
