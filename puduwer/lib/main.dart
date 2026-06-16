import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/entrenador/entrenador_home.dart';
import 'screens/alumno/alumno_home.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PudawerApp());
}

class PudawerApp extends StatelessWidget {
  const PudawerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puduwer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 1));
    final token = await AuthService.getToken();
    final tipo = await AuthService.getTipoUsuario();
    if (!mounted) return;

    if (token == null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else if (tipo == 'entrenador') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const EntrenadorHome()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AlumnoHome()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7C3AED),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.fitness_center, color: Colors.white, size: 52),
            ),
            const SizedBox(height: 20),
            const Text('Puduwer',
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
            const Text('Fitness Tracker',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
