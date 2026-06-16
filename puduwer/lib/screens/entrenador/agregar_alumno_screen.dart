import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class AgregarAlumnoScreen extends StatefulWidget {
  const AgregarAlumnoScreen({super.key});

  @override
  State<AgregarAlumnoScreen> createState() => _AgregarAlumnoScreenState();
}

class _AgregarAlumnoScreenState extends State<AgregarAlumnoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rutCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _edadCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final res = await AuthService.createAlumno({
        'rut': _rutCtrl.text.trim(),
        'nombre': _nombreCtrl.text.trim(),
        'edad': int.tryParse(_edadCtrl.text) ?? 0,
        'tipo_usuario': 'alumno',
      });
      if (!mounted) return;
      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alumno agregado'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        final body = jsonDecode(res.body);
        final errors = body['errors'];
        String msg = body['message'] ?? 'Error';
        if (errors != null) {
          msg = (errors as Map).values.expand((e) => e).join('\n');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error de conexión'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('Agregar Alumno'),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('👤 NUEVO ALUMNO',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: Color(0xFF7C3AED), letterSpacing: 1)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rutCtrl,
                decoration: _deco('RUT', Icons.badge_outlined, 'ej. 12345678-9'),
                validator: (v) => v!.isEmpty ? 'Ingresa el RUT' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nombreCtrl,
                decoration: _deco('Nombre completo', Icons.person_outline, ''),
                validator: (v) => v!.isEmpty ? 'Ingresa el nombre' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _edadCtrl,
                keyboardType: TextInputType.number,
                decoration: _deco('Edad', Icons.cake_outlined, 'ej. 22'),
                validator: (v) => v!.isEmpty ? 'Ingresa la edad' : null,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('← Volver'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loading ? null : _guardar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          : const Text('Guardar ✓',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _deco(String label, IconData icon, String hint) => InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF7C3AED)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      );
}
