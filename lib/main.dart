import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_guard.dart'; // Solo importamos el guardia

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de Supabase
  await Supabase.initialize(
    url: 'https://klehmepkdlzfgjizylax.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtsZWhtZXBrZGx6ZmdqaXp5bGF4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU2NTY1NjUsImV4cCI6MjA4MTIzMjU2NX0.Cz5caV2hslOpSWtvqIcDrHKPZbFfFOPiPumtPCkmCpA',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Compu IT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      // El home es el Guardia, él decide a dónde ir
      home: const AuthGuard(),
    );
  }
}