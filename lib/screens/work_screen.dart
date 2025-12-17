import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tutorial_screen.dart';

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD);

class WorkScreen extends StatefulWidget {
  const WorkScreen({super.key});
  @override
  State<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends State<WorkScreen> {
  final supabase = Supabase.instance.client;
  final _taskCtrl = TextEditingController();
  final _logCtrl = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _tasksStream;
  late final Stream<List<Map<String, dynamic>>> _logsStream;

  @override
  void initState() {
    super.initState();
    final userId = supabase.auth.currentUser!.id;
    _tasksStream = supabase.from('methodology_tasks').stream(primaryKey: ['id']).eq('user_id', userId).order('created_at');
    _logsStream = supabase.from('methodology_logs').stream(primaryKey: ['id']).eq('user_id', userId).order('created_at', ascending: false);
  }

  @override
  void dispose() { _taskCtrl.dispose(); _logCtrl.dispose(); super.dispose(); }

  Future<void> _addTask() async { 
    if (_taskCtrl.text.isEmpty) return; 
    await supabase.from('methodology_tasks').insert({'user_id': supabase.auth.currentUser!.id, 'title': _taskCtrl.text}); 
    _taskCtrl.clear(); 
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Tarea guardada"), backgroundColor: Colors.green, duration: Duration(seconds: 1)));
  }

  Future<void> _toggleTask(String id, bool status) async { await supabase.from('methodology_tasks').update({'is_completed': !status}).eq('id', id); }
  Future<void> _deleteTask(String id) async { await supabase.from('methodology_tasks').delete().eq('id', id); }
  
  Future<void> _addLog() async { 
    if (_logCtrl.text.isEmpty) return; 
    await supabase.from('methodology_logs').insert({'user_id': supabase.auth.currentUser!.id, 'content': _logCtrl.text}); 
    _logCtrl.clear(); 
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Bitácora guardada"), backgroundColor: Colors.green)); 
  }

  void _openTutorial() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const TutorialScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.7), borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.1), blurRadius: 15)]),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                 const SizedBox(width: 40),
                 const Column(children: [Text("GESTIÓN OPERATIVA", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kBabyBlueStrong)), Text("Día a día", style: TextStyle(color: Colors.blueGrey))]),
                 IconButton(onPressed: _openTutorial, icon: const Icon(Icons.menu_book, color: kBabyBlueStrong))
              ]),
            ),
            const SizedBox(height: 25),
            
            // --- SECCIÓN DE TAREAS ---
            _buildGlassContainer(
              title: "TÁCTICO: Tareas", icon: Icons.check_circle_outline,
              child: Column(children: [
                Row(children: [
                    Expanded(child: TextField(controller: _taskCtrl, decoration: InputDecoration(hintText: "Escribe una nueva tarea...", filled: true, fillColor: Colors.white.withOpacity(0.6), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)))), 
                    const SizedBox(width: 8),
                    
                    // BOTÓN 1: LIMPIAR / NUEVO (+)
                    Container(
                      decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
                      child: IconButton(
                        onPressed: () => _taskCtrl.clear(), // SOLO BORRA EL TEXTO
                        icon: const Icon(Icons.add, color: Colors.grey),
                        tooltip: "Borrar / Nuevo",
                      ),
                    ),
                    
                    const SizedBox(width: 8),

                    // BOTÓN 2: GUARDAR (AZUL)
                    ElevatedButton(
                      onPressed: _addTask, // GUARDA EN BASE DE DATOS
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBabyBlueStrong, 
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text("Guardar", style: TextStyle(fontWeight: FontWeight.bold)),
                    )
                ]),
                const SizedBox(height: 15),
                StreamBuilder<List<Map<String, dynamic>>>(stream: _tasksStream, builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: kBabyBlueStrong));
                  final tasks = snapshot.data!;
                  return Column(children: tasks.map((task) {
                    final isDone = task['is_completed'] as bool;
                    return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white)), child: ListTile(leading: IconButton(icon: Icon(isDone ? Icons.check_circle : Icons.circle_outlined, color: isDone ? Colors.green : kBabyBlueStrong), onPressed: () => _toggleTask(task['id'], isDone)), title: Text(task['title'], style: TextStyle(decoration: isDone ? TextDecoration.lineThrough : null, color: isDone ? Colors.grey : Colors.black87)), trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => _deleteTask(task['id']))));
                  }).toList());
                })
              ]),
            ),

            // --- SECCIÓN DE BITÁCORA ---
            _buildGlassContainer(
              title: "OPERATIVO: Bitácora", icon: Icons.edit_note,
              child: Column(children: [
                TextField(controller: _logCtrl, maxLines: 3, decoration: InputDecoration(hintText: "Reporte diario...", filled: true, fillColor: Colors.white.withOpacity(0.6), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none), contentPadding: const EdgeInsets.all(15))),
                const SizedBox(height: 10), 
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // BOTÓN LIMPIAR (+)
                    TextButton.icon(
                      onPressed: () => _logCtrl.clear(),
                      icon: const  Icon(Icons.delete_outline, color: Colors.redAccent),
                      label: const Text("Limpiar", style: TextStyle(color: Colors.grey)),
                    ),
                    const SizedBox(width: 10),
                    // BOTÓN GUARDAR
                    ElevatedButton.icon(
                      onPressed: _addLog, 
                      icon: const Icon(Icons.save), 
                      label: const Text("Registrar"), 
                      style: ElevatedButton.styleFrom(backgroundColor: kBabyBlueStrong, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)))
                    ),
                  ],
                ),
                const SizedBox(height: 15), const Divider(),
                StreamBuilder<List<Map<String, dynamic>>>(stream: _logsStream, builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  return Column(children: snapshot.data!.take(3).map((log) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: kBabyBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.history, size: 18, color: kBabyBlueStrong), const SizedBox(width: 10), Expanded(child: Text(log['content'], style: const TextStyle(fontSize: 14))), Text(log['log_date'].toString().substring(0, 10), style: const TextStyle(fontSize: 10, color: Colors.grey))]))).toList());
                })
              ]),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassContainer({required String title, required IconData icon, required Widget child}) {
    return Container(margin: const EdgeInsets.only(bottom: 25), padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withOpacity(0.9)), boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 5))]), child: Column(children: [Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: kBabyBlue.withOpacity(0.2), shape: BoxShape.circle), child: Icon(icon, color: kBabyBlueStrong, size: 26)), const SizedBox(width: 15), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87))]), const Divider(height: 30), child]));
  }
}