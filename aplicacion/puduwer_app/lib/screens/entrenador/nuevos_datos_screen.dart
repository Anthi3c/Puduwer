import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class NuevosDatosScreen extends StatefulWidget {
  final Map<String, dynamic> alumno;
  final int? rendimientoId;
  const NuevosDatosScreen({super.key, required this.alumno, this.rendimientoId});

  @override
  State<NuevosDatosScreen> createState() => _NuevosDatosScreenState();
}

class _NuevosDatosScreenState extends State<NuevosDatosScreen> {
  final _formKey = GlobalKey<FormState>();
  final _velCtrl = TextEditingController();
  final _altCtrl = TextEditingController();
  final _pesoCtrl = TextEditingController();
  final _resCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final data = {
      'rut_alumno': widget.alumno['rut'],
      'velocidad': double.tryParse(_velCtrl.text),
      'altura': double.tryParse(_altCtrl.text),
      'peso': double.tryParse(_pesoCtrl.text),
      'resistencia': double.tryParse(_resCtrl.text),
      'anotaciones': _notasCtrl.text.trim(),
      'fecha_ultima_revision': DateTime.now().toIso8601String().substring(0, 10),
    };

    try {
      final res = widget.rendimientoId != null
          ? await ApiService.updateRendimiento(widget.rendimientoId!, data)
          : await ApiService.createRendimiento(data);

      if (!mounted) return;
      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Datos guardados!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al guardar datos'), backgroundColor: Colors.red),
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
        title: const Text('Nuevos Datos'),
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
              const Text('📋 REGISTRAR MÉTRICAS',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: Color(0xFF7C3AED), letterSpacing: 1)),
              const SizedBox(height: 16),
              _campo('Velocidad', Icons.bolt, _velCtrl, 'ej. 12.4 km/h'),
              _campo('Altura', Icons.straighten, _altCtrl, 'ej. 175 cm'),
              _campo('Peso', Icons.monitor_weight, _pesoCtrl, 'ej. 70 kg'),
              _campo('Resistencia', Icons.fitness_center, _resCtrl, 'ej. 45 min'),
              const SizedBox(height: 4),
              TextFormField(
                controller: _notasCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Notas',
                  prefixIcon: const Icon(Icons.notes, color: Color(0xFF7C3AED)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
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
                          : const Text('¡Listo! ✓',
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

  Widget _campo(String label, IconData icon, TextEditingController ctrl, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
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
        ),
      ),
    );
  }
}
