import 'package:flutter/material.dart';
import '../../domain/admin_auth.dart';
import 'admin_inbox_screen.dart';
import 'price_list_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  final String target; // 'inbox' or 'prices'
  const AdminLoginScreen({super.key, required this.target});
  @override State<AdminLoginScreen> createState() => _State();
}
class _State extends State<AdminLoginScreen> {
  final pinCtrl = TextEditingController();
  final newPinCtrl = TextEditingController();
  bool isSetup = true, loading = false, showChange = false;
  @override void initState() { super.initState(); _check(); }
  Future<void> _check() async {
    isSetup = await AdminAuth.isSetup();
    setState(() {});
  }
  Future<void> _submit() async {
    setState(() => loading = true);
    if (!isSetup) {
      if (pinCtrl.text.length < 4) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN must be 4+ digits')));
        setState(() => loading = false); return;
      }
      await AdminAuth.setPin(pinCtrl.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin PIN set! Keep it secret. Do NOT share it.')));
      isSetup = true;
    } else {
      if (await AdminAuth.isLocked()) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Locked for 15 min after 5 wrong tries')));
        setState(() => loading = false); return;
      }
      final ok = await AdminAuth.verify(pinCtrl.text.trim());
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wrong PIN')));
        setState(() => loading = false); return;
      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => widget.target == 'prices' ? const PriceListScreen(isAdmin: true) : const AdminInboxScreen()));
      return;
    }
    setState(() => loading = false);
  }
  Future<void> _changePin() async {
    final ok = await AdminAuth.verify(pinCtrl.text.trim());
    if (!ok) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Current PIN wrong'))); return; }
    if (newPinCtrl.text.length < 4) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New PIN must be 4+ digits'))); return; }
    await AdminAuth.setPin(newPinCtrl.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN changed successfully')));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Admin Login - Kelvin Only')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(isSetup ? 'Enter your Admin PIN' : 'First time: CREATE your Admin PIN\nOnly you (Kelvin) must know it.', style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      TextField(controller: pinCtrl, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, decoration: InputDecoration(labelText: isSetup ? 'Admin PIN' : 'Create Admin PIN')),
      const SizedBox(height: 12),
      FilledButton(onPressed: loading ? null : _submit, child: Text(loading ? 'Checking...' : isSetup ? 'Unlock Admin' : 'Set PIN & Unlock')),
      if (isSetup) ...[
        const SizedBox(height: 20),
        SwitchListTile(value: showChange, onChanged: (v) => setState(() => showChange = v), title: const Text('Change PIN')),
        if (showChange) ...[
          TextField(controller: newPinCtrl, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, decoration: const InputDecoration(labelText: 'New PIN')),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: _changePin, child: const Text('Change PIN')),
        ],
        const SizedBox(height: 20),
        const Text('Security: PIN is stored as SHA-256 hash + salt, never plain text.\n5 wrong tries = locked 15 minutes.\nStudents cannot see Admin Inbox without PIN.', style: TextStyle(color: Colors.grey)),
      ],
    ]));
  }
}
