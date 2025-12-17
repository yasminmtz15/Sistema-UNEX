import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'resident_dashboard.dart';
import 'admin_dashboard.dart';

// --- COLORES TEMA AZUL BEBÉ ---
const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD);

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  // --- CONFIGURACIÓN DE SEGURIDAD ---
  final String _adminPassword = "compuitmkt2025\$"; 
  // ----------------------------------

  final TextEditingController _passwordController = TextEditingController();

  // --- NAVEGACIÓN DIRECTA ---
  void _forceNavigation(BuildContext context, String role) {
    Widget nextScreen = role == 'admin' ? const AdminDashboard() : const ResidentDashboard();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => nextScreen));
    _saveRoleInBackground(role);
  }

  Future<void> _saveRoleInBackground(String role) async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user != null) {
        await supabase.from('profiles').upsert({
          'id': user.id, 'email': user.email, 'role': role, 'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) { /* Ignorar error en background */ }
  }

  // --- DIÁLOGO ADMIN ---
  void _showAdminPasswordDialog(BuildContext context) {
    _passwordController.clear(); 
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isObscured = true;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              title: const Text("Acceso Admin", style: TextStyle(color: kBabyBlueStrong, fontWeight: FontWeight.bold)),
              content: TextField(
                controller: _passwordController,
                obscureText: isObscured,
                decoration: InputDecoration(
                  labelText: "PIN de Seguridad",
                  prefixIcon: const Icon(Icons.lock_outline, color: kBabyBlueStrong),
                  suffixIcon: IconButton(
                    icon: Icon(isObscured ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setStateDialog(() => isObscured = !isObscured),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kBabyBlueStrong, shape: const StadiumBorder()),
                  onPressed: () {
                    if (_passwordController.text == _adminPassword) {
                      Navigator.pop(context); 
                      _forceNavigation(context, 'admin'); 
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN Incorrecto'), backgroundColor: Colors.red));
                    }
                  },
                  child: const Text("Entrar", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [kBabyBlue, Color(0xFFE1F5FE)] 
        )
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent, elevation: 0,
          actions: [IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => Supabase.instance.client.auth.signOut())],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 40), // Márgenes laterales más cómodos
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch, // ESTO HACE QUE LAS CARDS SE ESTIREN
              children: [
                const Icon(Icons.verified_user, size: 90, color: Colors.white),
                const SizedBox(height: 20),
                const Text('Bienvenido', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.black12, blurRadius: 10)])),
                const SizedBox(height: 10),
                const Text('Selecciona tu perfil de acceso', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.white70)),
                
                const SizedBox(height: 50),

                // TARJETA RESIDENTE (Grande y bonita)
                _WideProfileCard(
                  title: 'Residente',
                  subtitle: 'Gestión de tareas y reportes',
                  icon: Icons.school,
                  color: kBabyBlueStrong,
                  onTap: () => _forceNavigation(context, 'residente'),
                ),

                const SizedBox(height: 25),

                // TARJETA ADMIN (Grande y bonita)
                _WideProfileCard(
                  title: 'Administrador',
                  subtitle: 'Supervisión y control',
                  icon: Icons.admin_panel_settings,
                  color: const Color(0xFF5E35B1), 
                  onTap: () => _showAdminPasswordDialog(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- NUEVO DISEÑO DE TARJETA: MÁS ANCHA Y ELEGANTE ---
class _WideProfileCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _WideProfileCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: double.infinity, // OCUPA TODO EL ANCHO
          padding: const EdgeInsets.all(25), // MUCHO AIRE INTERNO
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9), // Casi sólido para que resalte
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8)),
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Row(
            children: [
              // Icono con fondo degradado suave
              Container(
                height: 70, width: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 35, color: color),
              ),
              const SizedBox(width: 20),
              
              // Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.blueGrey[400])),
                  ],
                ),
              ),
              
              // Flecha
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              )
            ],
          ),
        ),
      ),
    );
  }
}