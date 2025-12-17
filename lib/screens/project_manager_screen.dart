import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD);

class ProjectManagerScreen extends StatefulWidget {
  const ProjectManagerScreen({super.key});

  @override
  State<ProjectManagerScreen> createState() => _ProjectManagerScreenState();
}

class _ProjectManagerScreenState extends State<ProjectManagerScreen> {
  final supabase = Supabase.instance.client;
  late final Stream<List<Map<String, dynamic>>> _projectsStream;

  @override
  void initState() {
    super.initState();
    final userId = supabase.auth.currentUser!.id;
    // Ordenamos por semana (o fecha) para que salgan en orden
    _projectsStream = supabase
        .from('project_tracker')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false); // Lo más nuevo arriba
  }

  Future<void> _updateProgress(String id, int newProgress) async {
    // Al hacer update, el Trigger de SQL actualizará la fecha automáticamente
    await supabase.from('project_tracker').update({'progress': newProgress}).eq('id', id);
  }

  Future<void> _toggleReceived(String id, bool currentStatus) async {
    await supabase.from('project_tracker').update({'is_received': !currentStatus}).eq('id', id);
  }

  // Ayuda para formatear la fecha simple (DD/MM)
  String _formatDate(String? isoString) {
    if (isoString == null) return "N/A";
    final date = DateTime.parse(isoString).toLocal();
    return "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2,'0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // --- CABECERA ---
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.1), blurRadius: 15)],
              ),
              child: const Column(
                children: [
                  Text("SEGUIMIENTO SEMANAL", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kBabyBlueStrong)),
                  Text("Reporte de avances por semana", style: TextStyle(color: Colors.blueGrey)),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // --- LISTA DE PROYECTOS ---
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _projectsStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: kBabyBlueStrong));
                final projects = snapshot.data!;
                
                if (projects.isEmpty) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(20)),
                      child: const Column(children: [
                        Icon(Icons.calendar_today, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Sin asignaciones activas.", style: TextStyle(color: Colors.grey)),
                      ]),
                    ),
                  );
                }

                return Column(
                  children: projects.map((project) {
                    return _buildProjectCard(
                      id: project['id'],
                      name: project['project_name'],
                      week: project['week_label'] ?? 'General', // NUEVO CAMPO
                      progress: project['progress'] ?? 0,
                      received: project['is_received'] ?? false,
                      updatedAt: project['updated_at'], // FECHA DE ACTIVIDAD
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectCard({
    required String id, 
    required String name, 
    required String week, 
    required int progress, 
    required bool received,
    required String? updatedAt
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: received ? Colors.green.withOpacity(0.5) : Colors.white),
        boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FILA SUPERIOR: Icono + Semana + Título
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: kBabyBlueStrong.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.assignment, color: kBabyBlueStrong, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ETIQUETA DE SEMANA (NUEVO)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: kBabyBlueStrong,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        week.toUpperCase(), 
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      name, 
                      style: TextStyle(
                        fontSize: 16, 
                        fontWeight: FontWeight.bold, 
                        color: received ? Colors.green : Colors.black87,
                        decoration: received ? TextDecoration.lineThrough : null
                      )
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const Divider(height: 25),
          
          // SLIDER DE AVANCE
          Row(
            children: [
              const Text("Avance:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              Expanded(
                child: Slider(
                  value: progress.toDouble(),
                  min: 0, max: 100, divisions: 100,
                  activeColor: received ? Colors.green : kBabyBlueStrong,
                  inactiveColor: kBabyBlue.withOpacity(0.3),
                  label: "$progress%",
                  onChanged: received ? null : (val) => _updateProgress(id, val.toInt()), 
                ),
              ),
              Text("$progress%", style: TextStyle(fontWeight: FontWeight.bold, color: received ? Colors.green : kBabyBlueStrong)),
            ],
          ),

          // PARTE INFERIOR: Fecha y Switch
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: received ? Colors.green.withOpacity(0.05) : kBabyBlue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20)
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // FECHA DE ÚLTIMA ACTIVIDAD (Vital para control semanal)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Última actividad:", style: TextStyle(fontSize: 10, color: Colors.grey)),
                    Text(_formatDate(updatedAt), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey[700])),
                  ],
                ),
                
                // SWITCH RECIBIDO
                Row(
                  children: [
                    Text(received ? "ENTREGADO" : "PENDIENTE", 
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: received ? Colors.green : Colors.grey)
                    ),
                    Switch(
                      value: received,
                      activeColor: Colors.green,
                      onChanged: (val) => _toggleReceived(id, val),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}