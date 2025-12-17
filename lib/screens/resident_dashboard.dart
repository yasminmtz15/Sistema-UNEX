import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:compu_it_link/services/drive_service.dart';

import 'profile_screen.dart';
import 'training_screen.dart';
import 'work_screen.dart';
import 'project_manager_screen.dart'; // <--- IMPORTAMOS EL NUEVO MANEJADOR

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD);

class CarpetaPersonalizada {
  String nombre; String idDrive; Color color;
  CarpetaPersonalizada(this.nombre, this.idDrive, this.color);
}

class ResidentDashboard extends StatefulWidget {
  const ResidentDashboard({super.key});
  @override
  State<ResidentDashboard> createState() => _ResidentDashboardState();
}

class _ResidentDashboardState extends State<ResidentDashboard> {
  // AHORA TENEMOS 5 PESTAÑAS:
  // 0: Carpetas (Files)
  // 1: Gestión (Bitácora)
  // 2: MANEJADOR (Proyectos) <--- NUEVO
  // 3: Cursos (Capacitación)
  // 4: Perfil
  int _selectedIndex = 0; 
  bool _isUploading = false;
  final DriveService _driveService = DriveService();
  final SupabaseClient supabase = Supabase.instance.client;
  List<CarpetaPersonalizada> misCarpetas = [];
  final _nombreCarpetaCtrl = TextEditingController();
  final _idCarpetaCtrl = TextEditingController();
  Color _colorCarpetaSel = kBabyBlue;
  final List<Color> _paletaColores = [kBabyBlue, Colors.pinkAccent.shade100, Colors.purpleAccent.shade100, Colors.deepPurpleAccent.shade100, Colors.indigoAccent.shade100, Colors.blueAccent.shade100, Colors.cyanAccent.shade100, Colors.tealAccent.shade100, Colors.greenAccent.shade200, Colors.limeAccent.shade400, Colors.amberAccent.shade200, Colors.orangeAccent.shade100, Colors.deepOrangeAccent.shade100, Colors.brown.shade300, Colors.blueGrey.shade300];

  @override
  void dispose() { _nombreCarpetaCtrl.dispose(); _idCarpetaCtrl.dispose(); super.dispose(); }

  Future<void> _subirArchivoEn(CarpetaPersonalizada carpeta) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      final fileBytes = result.files.first.bytes; final fileName = result.files.first.name; if (fileBytes == null) return;
      setState(() => _isUploading = true);
      try {
        String? driveFileId = await _driveService.uploadFileToDrive(fileName, fileBytes, carpeta.idDrive);
        if (driveFileId == null) throw "Error en Drive";
        await supabase.from('submissions').insert({'user_id': supabase.auth.currentUser!.id, 'drive_file_id': driveFileId, 'file_name': '[${carpeta.nombre}] $fileName', 'status': 'pendiente'});
        if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ Guardado en ${carpeta.nombre}'), backgroundColor: Colors.green));
      } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'))); } finally { setState(() => _isUploading = false); }
    }
  }

  void _mostrarDialogoAgregar() {
    _nombreCarpetaCtrl.clear(); _idCarpetaCtrl.clear(); _colorCarpetaSel = _paletaColores[0];
    showDialog(context: context, builder: (context) { return StatefulBuilder(builder: (context, setStateDialog) { return AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), backgroundColor: Colors.white.withOpacity(0.95), title: const Text("Nueva Carpeta", style: TextStyle(color: kBabyBlueStrong, fontWeight: FontWeight.bold)), content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: _nombreCarpetaCtrl, decoration: InputDecoration(labelText: "Nombre", border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)), prefixIcon: const Icon(Icons.label, color: kBabyBlueStrong))), const SizedBox(height: 15), TextField(controller: _idCarpetaCtrl, decoration: InputDecoration(labelText: "ID de Drive", border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)), prefixIcon: const Icon(Icons.vpn_key, color: kBabyBlueStrong))), const SizedBox(height: 20), const Align(alignment: Alignment.centerLeft, child: Text("Elige un color:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))), const SizedBox(height: 10), Wrap(spacing: 10, runSpacing: 10, children: _paletaColores.map((color) { return GestureDetector(onTap: () => setStateDialog(() => _colorCarpetaSel = color), child: Container(width: 35, height: 35, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: _colorCarpetaSel == color ? Border.all(width: 3, color: Colors.white) : null, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)]), child: _colorCarpetaSel == color ? const Icon(Icons.check, color: Colors.white, size: 20) : null)); }).toList())]))), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.grey))), ElevatedButton(onPressed: () { if (_nombreCarpetaCtrl.text.isNotEmpty && _idCarpetaCtrl.text.isNotEmpty) { setState(() { misCarpetas.add(CarpetaPersonalizada(_nombreCarpetaCtrl.text, _idCarpetaCtrl.text, _colorCarpetaSel)); }); Navigator.pop(context); } }, style: ElevatedButton.styleFrom(backgroundColor: kBabyBlueStrong, foregroundColor: Colors.white, shape: const StadiumBorder()), child: const Text("Crear"))]); }); });
  }

  void _mostrarFAQ() { showDialog(context: context, builder: (c) => AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), title: const Text("Ayuda", style: TextStyle(color: kBabyBlueStrong)), content: const Text("ID de Drive es el código al final de la URL."), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text("OK", style: TextStyle(color: kBabyBlueStrong)))])); }

  Widget _buildEscritorio() {
    return Column(children: [
      if (_isUploading) const LinearProgressIndicator(color: kBabyBlueStrong),
      Expanded(child: misCarpetas.isEmpty 
        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.cloud_queue, size: 80, color: kBabyBlueStrong), const SizedBox(height: 10), const Text("Espacio vacío", style: TextStyle(color: kBabyBlueStrong, fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 20), ElevatedButton.icon(onPressed: _mostrarDialogoAgregar, icon: const Icon(Icons.add), label: const Text("Crear Carpeta"), style: ElevatedButton.styleFrom(backgroundColor: kBabyBlueStrong, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))))]))
        : GridView.builder(padding: const EdgeInsets.all(20), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 0.85), itemCount: misCarpetas.length + 1, itemBuilder: (context, index) {
            if (index == misCarpetas.length) { return InkWell(onTap: _mostrarDialogoAgregar, borderRadius: BorderRadius.circular(30), child: Container(decoration: BoxDecoration(color: Colors.white.withOpacity(0.4), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withOpacity(0.6), width: 2)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_circle_outline, size: 35, color: Colors.white), SizedBox(height: 5), Text("Nueva", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))]))); }
            final carpeta = misCarpetas[index];
            return InkWell(onTap: () => _subirArchivoEn(carpeta), borderRadius: BorderRadius.circular(30), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: carpeta.color.withOpacity(0.85), borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: carpeta.color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))], border: Border.all(color: Colors.white.withOpacity(0.5))), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.folder, size: 45, color: Colors.white), const SizedBox(height: 5), Text(carpeta.nombre, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white))])));
          }))
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final photoUrl = user?.userMetadata?['avatar_url'];

    Widget bodyContent;
    switch (_selectedIndex) {
      case 0: bodyContent = _buildEscritorio(); break;
      case 1: bodyContent = const WorkScreen(); break; 
      case 2: bodyContent = const ProjectManagerScreen(); break; // <--- NUEVA PESTAÑA MANEJADOR
      case 3: bodyContent = const TrainingScreen(); break;
      case 4: bodyContent = const ProfileScreen(); break;
      default: bodyContent = _buildEscritorio();
    }

    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kBabyBlue, Color(0xFFE1F5FE)])),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withOpacity(0.3), elevation: 0,
          leading: Padding(padding: const EdgeInsets.all(8.0), child: CircleAvatar(backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null, backgroundColor: Colors.white, child: photoUrl == null ? const Icon(Icons.person, color: kBabyBlueStrong) : null)),
          title: Text(user?.userMetadata?['full_name'] ?? 'Mi Panel', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, shadows: [Shadow(color: Colors.black12, blurRadius: 2)])),
          actions: [IconButton(icon: const Icon(Icons.help_outline, color: Colors.white), onPressed: _mostrarFAQ), const SizedBox(width: 5)],
        ),
        body: bodyContent,
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white.withOpacity(0.9),
          indicatorColor: kBabyBlue.withOpacity(0.3),
          elevation: 0,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (int index) => setState(() => _selectedIndex = index),
          // AJUSTAMOS LAS ETIQUETAS PARA QUE QUEPAN BIEN
          destinations: const [
            NavigationDestination(icon: Icon(Icons.folder_open_outlined), selectedIcon: Icon(Icons.folder, color: kBabyBlueStrong), label: 'Files'),
            NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment, color: kBabyBlueStrong), label: 'Gestión'),
            NavigationDestination(icon: Icon(Icons.dashboard_customize_outlined), selectedIcon: Icon(Icons.dashboard, color: kBabyBlueStrong), label: 'Proyectos'), // NUEVO BOTÓN
            NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school, color: kBabyBlueStrong), label: 'Cursos'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: kBabyBlueStrong), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}