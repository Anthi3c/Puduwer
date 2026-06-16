import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'mis_datos_screen.dart';

class AlumnoHome extends StatefulWidget {
  const AlumnoHome({super.key});

  @override
  State<AlumnoHome> createState() => _AlumnoHomeState();
}

class _AlumnoHomeState extends State<AlumnoHome> {
  int _currentIndex = 1;
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _rendimiento;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _user = await AuthService.getUser();
    
    // Cargar rendimiento del alumno
    try {
      if (_user != null && _user!['rut'] != null) {
        final detRes = await AuthService.getAlumno(_user!['rut']);
        if (detRes.statusCode == 200) {
          final data = jsonDecode(detRes.body);
          final List rendList = data['rendimiento'] ?? [];
          if (rendList.isNotEmpty) {
            _rendimiento = rendList.last;
          }
        }
      }
    } catch (_) {}
    
    setState(() {});
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.exit_to_app, color: Color(0xFF7C3AED)),
          SizedBox(width: 8),
          Text('¿Desea cerrar sesión?'),
        ]),
        content: const Text('Se cerrará tu sesión activa.'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.logout();
    await AuthService.clearSession();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('INICIO'),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: () {}),
        ],
      ),
      body: _buildHome(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF7C3AED),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.exit_to_app), label: 'Salir'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Progreso'),
        ],
        onTap: (i) {
          if (i == 0) {
            _logout();
          } else if (i == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const MisDatosScreen()));
          } else {
            setState(() => _currentIndex = i);
          }
        },
      ),
    );
  }

  Widget _buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  '¡Bienvenido, ${_user?['name']?.split(' ').first ?? ''}!',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text('Revisa tu progreso',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🐭', style: TextStyle(fontSize: 40)),
                      SizedBox(width: 12),
                      Icon(Icons.arrow_forward, color: Colors.white70, size: 24),
                      SizedBox(width: 12),
                      Text('🦁', style: TextStyle(fontSize: 40)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MisDatosScreen()),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Ver Más →'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('RESUMEN RÁPIDO',
                      style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF),
                          letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _statRow(Icons.bolt, 'Vel.', _rendimiento?['velocidad']?.toString(), 'km/h'),
                  _statRow(Icons.fitness_center, 'Res.', _rendimiento?['resistencia']?.toString(), 'min'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String? value, String unit) {
    final hasValue = value != null && value.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 10),
          SizedBox(width: 50, child: Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13))),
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
