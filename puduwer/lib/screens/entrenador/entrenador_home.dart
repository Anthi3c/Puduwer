import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'alumno_detalle_screen.dart';
import 'agregar_alumno_screen.dart';

class EntrenadorHome extends StatefulWidget {
  const EntrenadorHome({super.key});

  @override
  State<EntrenadorHome> createState() => _EntrenadorHomeState();
}

class _EntrenadorHomeState extends State<EntrenadorHome> {
  List<dynamic> _alumnos = [];
  bool _loading = true;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    _user = await AuthService.getUser();
    try {
      final res = await AuthService.getAlumnos();
      if (res.statusCode == 200) {
        setState(() => _alumnos = jsonDecode(res.body));
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [Icon(Icons.exit_to_app, color: Color(0xFF7C3AED)), SizedBox(width: 8), Text('¿Cerrar sesión?')]),
        content: const Text('Se cerrará tu sesión activa.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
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
        title: const Text('Mis Alumnos'),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: () {}),
        ],
      ),
      drawer: _buildDrawer(),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7C3AED)))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _alumnos.isEmpty
                  ? const Center(child: Text('No hay alumnos registrados.', style: TextStyle(color: Color(0xFF9CA3AF))))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _alumnos.length,
                      itemBuilder: (_, i) => _AlumnoCard(
                        alumno: _alumnos[i],
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlumnoDetalleScreen(alumno: _alumnos[i]),
                            ),
                          );
                          _loadData();
                        },
                      ),
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF7C3AED),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AgregarAlumnoScreen()));
          _loadData();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF7C3AED),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.exit_to_app), label: 'Salir'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Alumnos'),
        ],
        onTap: (i) { if (i == 0) _logout(); },
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.sports, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 8),
                Text(_user?['name'] ?? 'Entrenador',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const Text('Entrenador', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Color(0xFF7C3AED)),
            title: const Text('Mis Alumnos'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}

class _AlumnoCard extends StatelessWidget {
  final Map<String, dynamic> alumno;
  final VoidCallback onTap;

  const _AlumnoCard({required this.alumno, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: const Color(0xFFEDE9FE),
          child: Text(
            alumno['nombre']?.substring(0, 1).toUpperCase() ?? 'A',
            style: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        title: Text(alumno['nombre'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('RUT: ${alumno['rut']}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
        onTap: onTap,
      ),
    );
  }
}
