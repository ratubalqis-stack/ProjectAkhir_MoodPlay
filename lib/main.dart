import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart'; // Menggunakan file konfigurasi online otomatis dari FlutterFire CLI
import 'splash_screen.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

void main() async {
  // Pastikan binding Flutter sudah siap sebelum inisialisasi Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Menginisialisasi Firebase secara ONLINE ke cloud server
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MoodPlayApp());
}

class MoodPlayApp extends StatelessWidget {
  const MoodPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoodPlay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F9FC),
        // Mempertahankan font Poppins premium secara global
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        primaryColor: const Color(0xFF8B5CF6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          primary: const Color(0xFF8B5CF6),
        ),
      ),
      // Set SplashScreen sebagai gerbang utama pertama kali aplikasi dibuka
      home: const SplashScreen(),
    );
  }
}

/// Wrapper Komponen untuk memisahkan logika pengecekan session auth dari root app.
/// Panggil widget [AuthWrapper] ini di dalam SplashScreen kamu setelah durasi delay / animasi selesai.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Jika Firebase masih loading mengambil data session di awal
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B5CF6),
              ),
            ),
          );
        }

        // Jika user terdeteksi sudah login sebelumnya, langsung lempar ke Dashboard
        if (snapshot.hasData) {
          return const DashboardScreen();
        }

        // Jika user belum login atau sesi habis, arahkan ke LoginScreen
        return const LoginScreen();
      },
    );
  }
}
