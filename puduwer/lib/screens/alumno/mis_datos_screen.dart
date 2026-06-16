import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class MisDatosScreen extends StatefulWidget {
  const MisDatosScreen({super.key});

  @override
  State<MisDatosScreen> createState() => _MisDatosScreenState();
}

class _MisDatosScreenState extends State<MisDatosScreen> {
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _rendimiento;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    _user = await AuthService.getUser();

    print('Cargando datos para usuario: $_user');

    // Obtener rendimiento usando el RUT del usuario actual
    try {
      if (_user != null && _user!['rut'] != null) {
        final rut = _user!['rut'];
        print('Buscando rendimiento para RUT: $rut');
        
        final detRes = await AuthService.getAlumno(rut);
        print('Response status: ${detRes.statusCode}');
        print('Response body: ${detRes.body}');
        
        if (detRes.statusCode == 200) {
          final data = jsonDecode(detRes.body);
          print('Alumno data: $data');
          
          final List rendList = data['rendimiento'] ?? [];
          print('Rendimiento list: $rendList');
          
          if (rendList.isNotEmpty) {
            setState(() => _rendimiento = rendList.last);
            print('Rendimiento loaded: $_rendimiento');
          } else {
            print('No rendimiento data found');
          }
        }
      }
    } catch (e) {
      print('Error loading data: $e');
    }
    setState(() => _loading = false);
  }

  Future<void> _rendirse() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🏳️ ¿Rendirse?'),
        content: const Text('Tu entrenador será notificado de que abandonas.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED)),
            child: const Text('Sí', style: TextStyle(color: Colors.white)),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.logout();
    await AuthService.clearSession();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('Mis Datos'),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: () {}),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7C3AED)))
          : SingleChildScrollView(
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
                            _user?['name']?.substring(0, 1).toUpperCase() ?? 'U',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_user?['name'] ?? '',
                                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text('Nivel 1',
                                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                            ),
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
                            const Text('MIS MÉTRICAS',
                                style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF),
                                    letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            _metricRow(Icons.bolt, 'Vel.', _rendimiento?['velocidad']?.toString(), 'km/h'),
                            _metricRow(Icons.straighten, 'Altura', _rendimiento?['altura']?.toString(), 'cm'),
                            _metricRow(Icons.monitor_weight, 'Peso', _rendimiento?['peso']?.toString(), 'kg'),
                            _metricRow(Icons.fitness_center, 'Res.', _rendimiento?['resistencia']?.toString(), 'min'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _rendirse,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFEE2E2), width: 1.5),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                      ),
                      child: const Row(
                        children: [
                          Text('🏳️', style: TextStyle(fontSize: 20)),
                          SizedBox(width: 10),
                          Text('¿Rendirse?',
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: const Color(0xFF7C3AED),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.exit_to_app), label: 'Salir'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Datos'),
        ],
        onTap: (i) {
          if (i == 0) _rendirse();
          if (i == 1) Navigator.pop(context);
        },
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
          SizedBox(width: 60, child: Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13))),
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
