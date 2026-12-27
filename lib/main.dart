import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'presentation/screens/create_errand_screen.dart';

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
      body: const Center(child: Text('Main Campus Kabwe only\nK15 inside campus | K35/K50 Town | K60/K90 Lusaka', textAlign: TextAlign.center)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateErrandScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
