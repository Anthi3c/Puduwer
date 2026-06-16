import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _rutCtrl = TextEditingController();
  final _edadCtrl = TextEditingController();
  String _tipoUsuario = 'alumno';
  bool _loading = false;
  bool _obscure = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final resultado = await AuthService.registrar(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        rut: _rutCtrl.text.trim(),
        nombre: _nameCtrl.text.trim(),
        tipoUsuario: _tipoUsuario,
        edad: _tipoUsuario == 'alumno' ? int.tryParse(_edadCtrl.text) : null,
      );
      
      if (resultado['exito']) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cuenta creada. Inicia sesión.'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        _showError(resultado['mensaje'] ?? 'Error al registrar');
      }
    } catch (e) {
      _showError('No se pudo conectar con el servidor: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _rutCtrl.dispose();
    _edadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tipo de usuario',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1F2937))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _tipoBtn('alumno', Icons.person, 'Alumno'),
                    const SizedBox(width: 12),
                    _tipoBtn('entrenador', Icons.sports, 'Entrenador'),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _rutCtrl,
                  decoration: _inputDeco('RUT (ej: 12345678-9)', Icons.assignment_ind),
                  validator: (v) => v!.isEmpty ? 'Ingresa tu RUT' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: _inputDeco('Nombre completo', Icons.badge_outlined),
                  validator: (v) => v!.isEmpty ? 'Ingresa tu nombre' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDeco('Correo electrónico', Icons.email_outlined),
                  validator: (v) => v!.isEmpty ? 'Ingresa tu correo' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: _inputDeco('Contraseña', Icons.lock_outline).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => v!.length < 6 ? 'Mínimo 6 caracteres' : null,
                ),
                if (_tipoUsuario == 'alumno') ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _edadCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _inputDeco('Edad', Icons.cake_outlined),
                    validator: (v) => v!.isEmpty ? 'Ingresa tu edad' : null,
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Registrarse',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tipoBtn(String value, IconData icon, String label) {
    final selected = _tipoUsuario == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tipoUsuario = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF7C3AED) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? const Color(0xFF7C3AED) : const Color(0xFFE5E7EB),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? Colors.white : const Color(0xFF9CA3AF)),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
        labelText: label,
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
