import 'package:flutter/material.dart';

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF0277BD);

class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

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
          backgroundColor: Colors.white.withOpacity(0.3),
          elevation: 0,
          title: const Text("Guía de Referencia", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white), // Flecha blanca
        ),
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // --- TABLA 1: ESTRATÉGICO ---
                _buildGlassTableCard(
                  title: "NIVEL 1: ESTRATÉGICO",
                  icon: Icons.flag,
                  columns: const ["Concepto", "Descripción", "Herramienta"],
                  rows: const [
                    ["Visión", "A dónde llegar", "Mapa"],
                    ["Misión", "Qué hacemos", "Definición"],
                    ["KPIs", "Indicadores", "Dashboard"],
                    ["Metas", "Objetivos", "OKRs"],
                  ],
                ),

                // --- TABLA 2: TÁCTICO ---
                _buildGlassTableCard(
                  title: "NIVEL 2: TÁCTICO",
                  icon: Icons.account_tree_outlined,
                  columns: const ["Área", "Acción", "Frecuencia"],
                  rows: const [
                    ["Procesos", "Definir pasos", "Mensual"],
                    ["Recursos", "Asignar", "Semanal"],
                    ["Plan", "Cronograma", "Semanal"],
                    ["Supervisión", "Revisión", "Quincenal"],
                  ],
                ),

                // --- TABLA 3: OPERATIVO ---
                _buildGlassTableCard(
                  title: "NIVEL 3: OPERATIVO",
                  icon: Icons.engineering_outlined,
                  columns: const ["Actividad", "Registro", "Output"],
                  rows: const [
                    ["Ejecución", "Hacer tarea", "Entregable"],
                    ["Bitácora", "Reporte", "Log App"],
                    ["Incidencias", "Problemas", "Ticket"],
                    ["Cierre", "Hecho", "Checklist"],
                  ],
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTableCard({
    required String title,
    required IconData icon,
    required List<String> columns,
    required List<List<String>> rows,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.9)),
        boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: kBabyBlue.withOpacity(0.2), shape: BoxShape.circle),
                child: Icon(icon, color: kBabyBlueStrong, size: 24),
              ),
              const SizedBox(width: 15),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            ],
          ),
          const Divider(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: kBabyBlueStrong),
              dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87),
              columnSpacing: 20,
              columns: columns.map((c) => DataColumn(label: Text(c))).toList(),
              rows: rows.map((row) {
                return DataRow(cells: row.map((cell) => DataCell(Text(cell))).toList());
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}