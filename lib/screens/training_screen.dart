import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';

const Color kBabyBlue = Color(0xFF81D4FA);
const Color kBabyBlueStrong = Color(0xFF039BE5);

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});
  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final supabase = Supabase.instance.client;
  
  final List<Map<String, dynamic>> _modules = [
    {'id': 'mod_1', 'title': 'NIVEL 1: INTRODUCCIÓN', 'desc': 'Visión general.', 'estimated_min': 30},
    {'id': 'mod_2', 'title': 'NIVEL 2: ESTRATÉGICO', 'desc': 'Objetivos y KPIs.', 'estimated_min': 60},
    {'id': 'mod_3', 'title': 'NIVEL 3: TÁCTICO & TH', 'desc': 'Gestión de Talento.', 'estimated_min': 45},
    {'id': 'mod_4', 'title': 'NIVEL 4: OPERATIVO', 'desc': 'Ejecución diaria.', 'estimated_min': 120},
  ];

  Map<String, String> _statusMap = {};
  Map<String, int> _timeMap = {};
  Map<String, Timer?> _timers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    _timers.forEach((key, timer) => timer?.cancel());
    super.dispose();
  }

  Future<void> _loadProgress() async {
    try {
      final userId = supabase.auth.currentUser!.id;
      final data = await supabase.from('training_progress').select().eq('user_id', userId);
      setState(() {
        for (var row in data) {
          _statusMap[row['topic_id']] = row['status'];
          _timeMap[row['topic_id']] = row['seconds_spent'];
        }
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProgress(String topicId) async {
    final userId = supabase.auth.currentUser!.id;
    await supabase.from('training_progress').upsert({
      'user_id': userId,
      'topic_id': topicId,
      'status': _statusMap[topicId] ?? 'pendiente',
      'seconds_spent': _timeMap[topicId] ?? 0,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id, topic_id');
  }

  void _toggleTimer(String topicId) {
    if (_timers[topicId] != null && _timers[topicId]!.isActive) {
      _timers[topicId]?.cancel();
      _timers[topicId] = null;
      _saveProgress(topicId);
      setState(() {});
    } else {
      setState(() { _statusMap[topicId] = 'en_curso'; });
      _timers[topicId] = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() { _timeMap[topicId] = (_timeMap[topicId] ?? 0) + 1; });
      });
    }
  }

  void _markCompleted(String topicId) {
    _timers[topicId]?.cancel();
    _timers[topicId] = null;
    setState(() { _statusMap[topicId] = 'completado'; });
    _saveProgress(topicId);
  }

  String _formatTime(int seconds) {
    final int h = seconds ~/ 3600;
    final int m = (seconds % 3600) ~/ 60;
    final int s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        child: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.white))
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // CABECERA
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    const Text("PLAN DE CAPACITACIÓN", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kBabyBlueStrong)),
                    const SizedBox(height: 5),
                    const Text("Controla tus tiempos y avanza por niveles", style: TextStyle(color: Colors.blueGrey)),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              ..._modules.map((mod) => _buildModuleCard(mod)).toList(),
              const SizedBox(height: 60),
            ],
          ),
      ),
    );
  }

  Widget _buildModuleCard(Map<String, dynamic> mod) {
    String id = mod['id'];
    String status = _statusMap[id] ?? 'pendiente';
    int seconds = _timeMap[id] ?? 0;
    bool isRunning = _timers[id] != null && _timers[id]!.isActive;

    Color iconColor = status == 'completado' ? Colors.green : kBabyBlueStrong;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isRunning ? kBabyBlueStrong : Colors.white, width: isRunning ? 2 : 1),
        boxShadow: [BoxShadow(color: kBabyBlue.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(status == 'completado' ? Icons.check : Icons.school, color: iconColor),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(mod['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(mod['desc'], style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ]),
                ),
              ],
            ),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(color: Colors.blueGrey[50], borderRadius: BorderRadius.circular(20)),
                  child: Text(_formatTime(seconds), style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, color: Colors.blueGrey[800], fontSize: 16)),
                ),
                if (status != 'completado')
                  Row(children: [
                    IconButton(
                      onPressed: () => _toggleTimer(id), 
                      icon: Icon(isRunning ? Icons.pause_circle_filled : Icons.play_circle_fill),
                      color: kBabyBlueStrong, iconSize: 45,
                    ),
                    const SizedBox(width: 5),
                    IconButton(onPressed: () => _markCompleted(id), icon: const Icon(Icons.check_circle_outline), color: Colors.green, iconSize: 30),
                  ])
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: const Text("COMPLETADO", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                  )
              ],
            )
          ],
        ),
      ),
    );
  }
}