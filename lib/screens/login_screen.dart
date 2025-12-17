import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  Future<void> _googleSignIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'http://localhost:3000',
        scopes: 'https://www.googleapis.com/auth/drive.file',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. EL FONDO: Un degradado elegante
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A237E), // Azul oscuro
              Color(0xFFA4DDFF), // Turquesa claro
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              // 2. LA TARJETA: Bordes redondeados y sombra
              elevation: 8,
              color: Colors.white.withOpacity(0.80), // Fondo blanco con 80% de opacidad (20% transparente)
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TU LOGO (El que subiste antes)
                    // Si falla, muestra un icono de respaldo
                    Image.asset(
                      'assets/images/logo.png',
                      height: 200,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.business, size: 200, color: Colors.blueGrey);
                      },
                    ),
                    
                    const SizedBox(height: 20),
                    const Text(
                      'CompuIT Marketing',
                        style: TextStyle(
                        fontSize: 26, 
                        fontWeight: FontWeight.bold,
                        color: Colors.blue
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Portal de Gestión de Archivos',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
            
                    // 3. EL BOTÓN ESTILO GOOGLE OFICIAL
                    _isLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity, // Ocupa todo el ancho
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _googleSignIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black54,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30), // Botón redondeado
                                  side: const BorderSide(color: Colors.grey, width: 0.5), // Borde fino
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Logo de Google desde internet (para que funcione ya)
                                  Image.network(
                                    'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1200px-Google_%22G%22_logo.svg.png',
                                    height: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Continuar con Google',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}