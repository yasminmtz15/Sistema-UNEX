import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection_screen.dart'; // Importamos la nueva pantalla

class AuthGuard extends StatelessWidget {
  const AuthGuard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final session = snapshot.data?.session;

        // 1. Si NO hay sesión -> Login
        if (session == null) {
          return const LoginScreen();
        }

        // 2. Si SI hay sesión -> Pantalla de Selección de Rol
        // (Aquí el usuario decidirá qué es)
        return const RoleSelectionScreen();
      },
    );
  }
}