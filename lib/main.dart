import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'presentation/screens/create_errand_screen.dart';
import 'presentation/screens/admin_inbox_screen.dart';
import 'presentation/screens/price_list_screen.dart';
import 'presentation/screens/register_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const ProviderScope(child: KmErrandApp()));
}

class KmErrandApp extends StatelessWidget {
  const KmErrandApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KMErrand - Main Campus Kabwe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KMErrand')),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('Main Campus Kabwe only\nK15 inside campus | K35/K50 Town | K60/K90 Lusaka', textAlign: TextAlign.center),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text('1. Register (First Time)')),
        const SizedBox(height: 8),
        FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateErrandScreen())), child: const Text('2. New Errand')),
        TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminInboxScreen())), child: const Text('Admin Inbox (Kelvin)')),
        TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PriceListScreen())), child: const Text('Kabwe Prices')),
        TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PriceListScreen(isAdmin: true))), child: const Text('Edit Prices (Kelvin)')),
      ])),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateErrandScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
