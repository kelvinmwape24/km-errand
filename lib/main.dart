import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'presentation/screens/create_errand_screen.dart';
import 'presentation/screens/admin_inbox_screen.dart';
import 'presentation/screens/price_list_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'domain/contact.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const ProviderScope(child: KmErrandApp()));
}
class KmErrandApp extends StatelessWidget {
  const KmErrandApp({super.key});
  @override Widget build(BuildContext context) {
    return MaterialApp(title: 'KMErrand', debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), useMaterial3: true),
      home: const HomeScreen());
  }
}
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  Widget card(BuildContext c, {required IconData icon, required String title, required String sub, required VoidCallback onTap, Color? color}) {
    return Card(child: ListTile(leading: CircleAvatar(backgroundColor: color ?? Colors.green, child: Icon(icon, color: Colors.white)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(sub), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KMErrand - Main Campus')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Save K100. Pay K35.', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('No need to go to town. Kelvin buys in ShopRite / Kabwe Town and delivers to your doorstep.'),
          SizedBox(height: 8),
          Text('K15 Inside Campus  •  K35/K50 Town  •  K60/K90 Lusaka', style: TextStyle(fontWeight: FontWeight.bold)),
        ])),
        const SizedBox(height: 16),
        card(context, icon: Icons.person_add, title: '1. Register', sub: 'First time only - name + phone + hostel', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()))),
        card(context, icon: Icons.shopping_basket, title: '2. New Errand', sub: 'Type list OR photo budget - send to Kelvin', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateErrandScreen()))),
        card(context, icon: Icons.price_change, title: 'Kabwe Prices', sub: 'ShopRite & Town - what is available + prices', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PriceListScreen()))),
        card(context, icon: Icons.admin_panel_settings, title: 'Admin Inbox (Kelvin)', sub: 'See all errands - accept / deliver', color: Colors.orange, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminInboxScreen()))),
        card(context, icon: Icons.edit, title: 'Edit Prices (Kelvin)', sub: 'Update ShopRite prices', color: Colors.orange, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PriceListScreen(isAdmin: true)))),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => Contact.whatsapp('Hi Kelvin, I need help with KMErrand. Main Campus Kabwe.'), icon: const Icon(Icons.chat), label: const Text('WhatsApp Kelvin')),
        TextButton.icon(onPressed: Contact.callKelvin, icon: const Icon(Icons.call), label: const Text('Call Kelvin 0772662225')),
      ]),
    );
  }
}
