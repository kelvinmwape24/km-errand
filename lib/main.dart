import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'presentation/screens/register_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://bqdpfujmfmedjpqptjzu.supabase.co',
    publishableKey: 'sb_publishable_ZGralIErj_dV8OO3WI5jww_JzU2i-cz',
  );
  runApp(const KmErrandApp());
}

class KmErrandApp extends StatelessWidget {
  const KmErrandApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KM Errand',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const RegisterScreen(),
    );
  }
}

// Keep old name working too
typedef MyApp = KmErrandApp;
