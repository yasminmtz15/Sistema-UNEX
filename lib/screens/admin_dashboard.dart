import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD);

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  final supabase = Supabase.instance.client;
  
  // Para el formulario de asignación
  final _projectTitleCtrl = TextEditingController();
  String? _selectedStudentId;
  String _selectedWeek = 'Semana 1';
  final List<String> _weeks = ['Semana 1', 'Semana 2', 'Semana 3', 'Semana 4', 'Semana 5', 'Semana 6'];

  // Tab Controller para la vista tipo Excel
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _weeks.length, vsync: this);
  }

  @override
  void dispose() {
    _projectTitleCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // --- LÓGICA: CREAR ASIGNACIÓN ---
  Future<void> _assignProject() async {
    if (_projectTitleCtrl.text.isEmpty || _selectedStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ Faltan datos")));
      return;
    }

    try {
      await supabase.from('project_tracker').insert({
        'user_id': _selectedStudentId,
        'project_name': _projectTitleCtrl.text,
        'week_label': _selectedWeek,
        'progress': 0,
        'is_received': false,
      });

      _projectTitleCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Tarea Asignada Exitosamente"), backgroundColor: Colors.green));
      setState(() {}); // Recargar UI
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // --- VISTA 1: DASHBOARD (ESTADÍSTICAS) ---
  Widget _buildStatsView() {
    // Consultamos TODOS los proyectos
    final stream = supabase.from('project_tracker').stream(primaryKey: ['id']);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final projects = snapshot.data!;
        if (projects.isEmpty) return const Center(child: Text("Sin datos globales"));

        // Cálculos matemáticos
        int total = projects.length;
        int completed = projects.where((p) => p['is_received'] == true).length;
        int pending = total - completed;
        double avgProgress = projects.fold(0, (sum, item) => sum + (item['progress'] as int)) / total;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text("RESUMEN GLOBAL", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            
            // TARJETAS DE NÚMEROS GRANDES
            Row(
              children: [
                Expanded(child: _buildStatCard("Total", "$total", Icons.folder, Colors.white)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard("Promedio", "${avgProgress.toStringAsFixed(1)}%", Icons.trending_up, Colors.white)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildStatCard("Entregados", "$completed", Icons.check_circle, Colors.greenAccent)),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard("Pendientes", "$pending", Icons.hourglass_empty, Colors.orangeAccent)),
              ],
            ),
            
            const SizedBox(height: 30),
            _buildGlassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Eficiencia del Grupo", style: TextStyle(fontWeight: FontWeight.bold, color: kBabyBlueStrong)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: avgProgress / 100,
                    minHeight: 20,
                    backgroundColor: Colors.grey[200],
                    color: avgProgress > 80 ? Colors.green : (avgProgress > 50 ? Colors.orange : Colors.red),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 5),
                  Text("${avgProgress.toStringAsFixed(1)}% completado del total asignado", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            )
          ],
        );
      },
    );
  }

  // --- VISTA 2: SEGUIMIENTO (TIPO EXCEL CON TABS) ---
  Widget _buildTrackerView() {
    return Column(
      children: [
        // Pestañas Superiores (Semanas)
        Container(
          color: Colors.white.withOpacity(0.2),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: kBabyBlueStrong,
            unselectedLabelColor: Colors.white70,
            indicatorColor: kBabyBlueStrong,
            indicatorWeight: 4,
            tabs: _weeks.map((w) => Tab(text: w)).toList(),
          ),
        ),
        
        // Contenido de la Tabla
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: _weeks.map((week) {
              return _buildWeekTable(week);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekTable(String week) {
    // Traemos proyectos SOLO de esa semana, e intentamos traer datos del usuario (profiles)
    // Nota: Para traer el nombre del usuario necesitas hacer un 'select' con join.
    // Aquí haremos una versión simplificada: Traemos todo y filtramos.
    
    final stream = supabase
        .from('project_tracker')
        .stream(primaryKey: ['id'])
        .eq('week_label', week)
        .order('created_at');

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;
        
        if (data.isEmpty) return Center(child: Text("Sin asignaciones en $week", style: const TextStyle(color: Colors.white70)));

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal, // Scroll horizontal como Excel
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.white.withOpacity(0.9)),
              dataRowColor: WidgetStateProperty.all(Colors.white.withOpacity(0.5)),
              columns: const [
                DataColumn(label: Text("ID Usuario", style: TextStyle(fontWeight: FontWeight.bold))), // Idealmente Nombre
                DataColumn(label: Text("Proyecto", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Avance", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Estado", style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Acción", style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: data.map((row) {
                bool isDone = row['is_received'] ?? false;
                return DataRow(cells: [
                  DataCell(Text(row['user_id'].toString().substring(0, 8) + "...")), // Muestra ID corto
                  DataCell(Text(row['project_name'], style: const TextStyle(fontWeight: FontWeight.w500))),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (row['progress'] > 80) ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8)
                    ),
                    child: Text("${row['progress']}%"),
                  )),
                  DataCell(Icon(isDone ? Icons.check_circle : Icons.hourglass_empty, color: isDone ? Colors.green : Colors.grey)),
                  DataCell(IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteProject(row['id']),
                  )),
                ]);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteProject(String id) async {
    await supabase.from('project_tracker').delete().eq('id', id);
    setState(() {});
  }

  // --- VISTA 3: ASIGNAR (FORMULARIO) ---
  Widget _buildAssignView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _buildGlassContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [Icon(Icons.send, color: kBabyBlueStrong), SizedBox(width: 10), Text("NUEVA ASIGNACIÓN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kBabyBlueStrong))]),
                const Divider(height: 30),
                
                // 1. SELECTOR DE ALUMNO
                const Text("Seleccionar Alumno:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 5),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: supabase.from('profiles').select(), // Trae todos los perfiles
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const LinearProgressIndicator();
                    final students = snapshot.data!;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade300)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStudentId,
                          hint: const Text("Elige un estudiante"),
                          isExpanded: true,
                          items: students.map((s) {
                            // Intenta obtener nombre o email, si no usa ID
                            String label = s['email'] ?? s['id']; 
                            // Si tienes columna 'full_name' en profiles, úsala: s['full_name'] ?? ...
                            return DropdownMenuItem(value: s['id'].toString(), child: Text(label));
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedStudentId = val),
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 20),

                // 2. SELECTOR DE SEMANA
                const Text("Semana de Trabajo:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade300)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedWeek,
                      isExpanded: true,
                      items: _weeks.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                      onChanged: (val) => setState(() => _selectedWeek = val!),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 3. NOMBRE DEL PROYECTO
                const Text("Descripción / Tarea:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 5),
                TextField(
                  controller: _projectTitleCtrl,
                  decoration: InputDecoration(
                    hintText: "Ej. Mantenimiento Preventivo Lab 2",
                    filled: true, fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)
                  ),
                ),

                const SizedBox(height: 30),

                // BOTÓN ENVIAR
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _assignProject,
                    icon: const Icon(Icons.check_circle),
                    label: const Text("ASIGNAR TAREA"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kBabyBlueStrong,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- ESTRUCTURA PRINCIPAL ---
  @override
  Widget build(BuildContext context) {
    Widget content;
    switch (_selectedIndex) {
      case 0: content = _buildStatsView(); break;
      case 1: content = _buildTrackerView(); break;
      case 2: content = _buildAssignView(); break;
      default: content = _buildStatsView();
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFF0277BD), Color(0xFF81D4FA)] // Degradado más oscuro para el Admin
        )
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withOpacity(0.2),
          title: const Text("PANEL ADMINISTRADOR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.exit_to_app, color: Colors.white),
              onPressed: () => supabase.auth.signOut(), // Salir
            )
          ],
        ),
        body: content,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          backgroundColor: Colors.white.withOpacity(0.9),
          indicatorColor: kBabyBlue,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard), label: "Dashboard"),
            NavigationDestination(icon: Icon(Icons.table_chart), label: "Seguimiento"),
            NavigationDestination(icon: Icon(Icons.assignment_ind), label: "Asignar"),
          ],
        ),
      ),
    );
  }

  // Widgets Auxiliares
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
      ),
      child: Column(
        children: [
          Icon(icon, color: kBabyBlueStrong, size: 30),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kBabyBlueStrong)),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: child,
    );
  }
}