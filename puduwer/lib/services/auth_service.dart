import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // FIREBASE AUTH
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final idToken = await userCredential.user!.getIdToken() ?? '';
      final firebaseUid = userCredential.user!.uid;
      await saveToken(idToken);

      // Obtener datos del usuario desde el backend
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'firebase_uid': firebaseUid}),
      );

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await saveUser(data['usuario']);
        return {'exito': true, 'usuario': data['usuario']};
      } else {
        try {
          final errorData = jsonDecode(response.body);
          return {'exito': false, 'mensaje': errorData['mensaje'] ?? 'Error al obtener datos del usuario (${response.statusCode})'};
        } catch (e) {
          return {'exito': false, 'mensaje': 'Error: ${response.statusCode} - ${response.body}'};
        }
      }
    } on FirebaseAuthException catch (e) {
      return {'exito': false, 'mensaje': _mensajeFirebase(e.code)};
    }
  }

  static Future<Map<String, dynamic>> registrar({
    required String email,
    required String password,
    required String rut,
    required String nombre,
    required String tipoUsuario,
    int? edad,
  }) async {
    try {
      print('=== Starting registration ===');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final idToken = await userCredential.user!.getIdToken() ?? '';
      final firebaseUid = userCredential.user!.uid;

      print('Firebase account created. UID: $firebaseUid');

      final body = {
        'firebase_uid': firebaseUid,
        'rut': rut,
        'nombre': nombre,
        'email': email,
        'tipo_usuario': tipoUsuario,
        if (edad != null) 'edad': edad,
      };

      print('Sending registration request to $baseUrl/register');
      print('Body: $body');

      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      print('Register response status: ${response.statusCode}');
      print('Register response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        await saveToken(idToken);
        await saveUser(data['usuario']);
        print('Registration successful!');
        return {'exito': true, 'usuario': data['usuario']};
      } else {
        print('Registration failed with status ${response.statusCode}');
        return {'exito': false, 'mensaje': data['mensaje'] ?? 'Error al registrar (${response.statusCode})'};
      }
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      return {'exito': false, 'mensaje': _mensajeFirebase(e.code)};
    } catch (e) {
      print('Registration Error: $e');
      return {'exito': false, 'mensaje': 'Error al registrar: $e'};
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
    await clearSession();
  }

  static String _mensajeFirebase(String code) {
    switch (code) {
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'email-already-in-use':
        return 'El email ya está registrado';
      case 'invalid-email':
        return 'El email no es válido';
      case 'user-disabled':
        return 'El usuario ha sido deshabilitado';
      case 'user-not-found':
        return 'El usuario no existe';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'too-many-requests':
        return 'Demasiados intentos fallidos. Intenta más tarde';
      default:
        return 'Error de autenticación: $code';
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
    await prefs.setString('tipo_usuario', user['tipo_usuario'] ?? 'alumno');
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('user');
    if (str == null) return null;
    return jsonDecode(str);
  }

  static Future<String?> getTipoUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('tipo_usuario');
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    await prefs.remove('tipo_usuario');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> logoutHttp() async {
    return http.post(
      Uri.parse('$baseUrl/logout'),
      headers: await _headers(),
    );
  }

  // ALUMNOS
  static Future<http.Response> getAlumnos() async {
    return http.get(Uri.parse('$baseUrl/alumnos'), headers: await _headers());
  }

  static Future<http.Response> getAlumno(String rut) async {
    return http.get(Uri.parse('$baseUrl/alumnos/$rut'), headers: await _headers());
  }

  static Future<http.Response> createAlumno(Map<String, dynamic> data) async {
    return http.post(
      Uri.parse('$baseUrl/alumnos'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> deleteAlumno(String rut) async {
    return http.delete(Uri.parse('$baseUrl/alumnos/$rut'), headers: await _headers());
  }

  // RENDIMIENTO
  static Future<http.Response> createRendimiento(Map<String, dynamic> data) async {
    return http.post(
      Uri.parse('$baseUrl/rendimiento-alumno'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> updateRendimiento(int id, Map<String, dynamic> data) async {
    return http.put(
      Uri.parse('$baseUrl/rendimiento-alumno/$id'),
      headers: await _headers(),
      body: jsonEncode(data),
    );
  }
}
