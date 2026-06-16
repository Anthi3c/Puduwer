import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'nuevos_datos_screen.dart';

class AlumnoDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> alumno;
  const AlumnoDetalleScreen({super.key, required this.alumno});

  @override
  State<AlumnoDetalleScreen> createState() => _AlumnoDetalleScreenState();
}

class _AlumnoDetalleScreenState extends State<AlumnoDetalleScreen> {
  Map<String, dynamic>? _rendimiento;

  @override
  void initState() {
    super.initState();
    _loadRendimiento();
  }

  Future<void> _loadRendimiento() async {
    try {
      final res = await AuthService.getAlumno(widget.alumno['rut']);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List rendList = data['rendimiento'] ?? [];
        if (rendList.isNotEmpty) {
          setState(() => _rendimiento = rendList.last);
        }
      }
    } catch (_) {}
  }

  Future<void> _eliminarAlumno() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('⚠️ ¿Renunciar al alumno?'),
        content: Text('Esta acción eliminará a ${widget.alumno['nombre']} de tu lista. No se puede deshacer.'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sí, renunciar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final res = await AuthService.deleteAlumno(widget.alumno['rut']);
    if (!mounted) return;
    if (res.statusCode == 200) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al eliminar alumno'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final alumno = widget.alumno;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: Text(alumno['nombre'] ?? ''),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white24,
                    child: Text(
                      alumno['nombre']?.substring(0, 1).toUpperCase() ?? 'A',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(alumno['nombre'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('RUT: ${alumno['rut']}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      Text('Última revisión: ${_rendimiento?['updated_at']?.substring(0, 10) ?? 'Sin datos'}',
                          style: const TextStyle(color: Colors.white60, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MÉTRICAS',
                          style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _metricRow(Icons.bolt, 'Velocidad',
                          _rendimiento?['velocidad']?.toString(), 'km/h'),
                      _metricRow(Icons.straighten, 'Altura',
                          _rendimiento?['altura']?.toString(), 'cm'),
                      _metricRow(Icons.monitor_weight, 'Peso',
                          _rendimiento?['peso']?.toString(), 'kg'),
                      _metricRow(Icons.fitness_center, 'Resistencia',
                          _rendimiento?['resistencia']?.toString(), 'min'),
                    ],
                  ),
                ),
              ),
            ),
            if (_rendimiento?['anotaciones'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('NOTAS',
                            style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(_rendimiento!['anotaciones'],
                            style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937))),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  onPressed: _eliminarAlumno,
                  style: IconButton.styleFrom(backgroundColor: const Color(0xFFFEE2E2)),
                  icon: const Icon(Icons.close, color: Colors.red),
                  iconSize: 28,
                ),
                const SizedBox(width: 20),
                IconButton.filled(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NuevosDatosScreen(
                          alumno: alumno,
                          rendimientoId: _rendimiento?['id'],
                        ),
                      ),
                    );
                    _loadRendimiento();
                  },
                  style: IconButton.styleFrom(backgroundColor: const Color(0xFFEDE9FE)),
                  icon: const Icon(Icons.edit, color: Color(0xFF7C3AED)),
                  iconSize: 28,
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF7C3AED),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.exit_to_app), label: 'Salir'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Alumnos'),
        ],
        onTap: (_) {},
      ),
    );
  }

  Widget _metricRow(IconData icon, String label, String? value, String unit) {
    final hasValue = value != null && value.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
          ),
          Text(
            hasValue ? '$value $unit' : '— sin datos —',
            style: TextStyle(
              fontSize: 14,
              fontWeight: hasValue ? FontWeight.w700 : FontWeight.w400,
              color: hasValue ? const Color(0xFF1F2937) : const Color(0xFFD1D5DB),
              fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
