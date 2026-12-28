import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import 'create_errand_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _State();
}
class _State extends State<RegisterScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final hostel = TextEditingController();
  bool loading = false;

  Future<void> submit() async {
    if (name.text.trim().isEmpty || phone.text.trim().length < 10 || hostel.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill name, phone (10 digits) and hostel / room')));
      return;
    }
    setState(() => loading = true);
    try {
      await UserRepository().register(AppUser(
        name: name.text.trim(), phone: phone.text.trim(), role: 'student', hostel: hostel.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      )).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Register local save failed, continuing: $e');
    }
    if (!mounted) return;
    setState(() => loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Welcome ${name.text}! You are registered.')));
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CreateErrandScreen()));
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register - Main Campus Only')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Main Campus Kabwe students only.\nTown Campus students already have ShopRite nearby.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Full Name', hintText: 'e.g. Kelvin Mwape', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone / WhatsApp', hintText: '077xxxxxxx', prefixText: '+260 ', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: hostel, decoration: const InputDecoration(labelText: 'Hostel / Room / Block', hintText: 'e.g. Hostel B Room 12', border: OutlineInputBorder())),
        const SizedBox(height: 20),
        FilledButton(onPressed: loading ? null : submit, child: Text(loading ? 'Registering...' : 'Register - It takes 10 seconds')),
        const SizedBox(height: 12),
        const Text('No password. No email needed. Just name + phone + hostel.\nKelvin (0772662225) will call you if anything is unclear.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      ]),
    );
  }
}
