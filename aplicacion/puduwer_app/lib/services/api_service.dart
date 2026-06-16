import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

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

  // AUTH
  static Future<http.Response> login(String email, String password) async {
    return http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  static Future<http.Response> register(String name, String email,
      String password, String tipoUsuario) async {
    return http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'tipo_usuario': tipoUsuario,
      }),
    );
  }

  static Future<http.Response> logout() async {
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
