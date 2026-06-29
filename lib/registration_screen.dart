import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'services/auth_service.dart'; // Import AuthService untuk mendaftarkan akun ke Firebase

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;
  bool _isLoading =
      false; // Pengendali efek loading saat proses registrasi berlangsung

  // Controller untuk mengambil data dari masing-masing kolom input
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Fungsi eksekusi pendaftaran akun ke Firebase Database
  void _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // 1. Validasi kolom kosong
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom wajib diisi!')),
      );
      return;
    }

    // 2. Validasi panjang password minimal 6 karakter (syarat mutlak Firebase)
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal harus 6 karakter!')),
      );
      return;
    }

    // 3. Validasi kesamaan password dan confirm password
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password tidak cocok!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Daftarkan ke auth sistem sekaligus buatkan dokumen profil di Firestore
      await AuthService().signUp(
        email: email,
        password: password,
        name: name,
      );

      // Jika pendaftaran sukses, balikkan halaman ke Login.
      // Karena di main.dart terpasang StreamBuilder, aplikasi akan otomatis diarahkan masuk ke Dashboard!
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Gagal mendaftar: ${e.toString().split(']').last.trim()}')),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    // Bersihkan seluruh controller dari memori perangkat saat halaman ditutup
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF2D2A4A), size: 20),
          onPressed: () {
            Navigator.pop(context); // Kembali ke halaman Login
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Teks Register
              const Text(
                'Create Account ✨',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D2A4A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Mulai langkah awal perjalanan sehatmu bersama MoodPlay.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF75759E),
                ),
              ),
              const SizedBox(height: 30),

              // Input Nama Lengkap
              _buildInputLabel('Full Name'),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController, // Hubungkan controller nama
                keyboardType: TextInputType.name,
                decoration: _inputDecoration('John Doe'),
              ),
              const SizedBox(height: 20),

              // Input Email
              _buildInputLabel('Email'),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController, // Hubungkan controller email
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration('example@mail.com'),
              ),
              const SizedBox(height: 20),

              // Input Password
              _buildInputLabel('Password'),
              const SizedBox(height: 8),
              TextField(
                controller:
                    _passwordController, // Hubungkan controller password
                obscureText: _isPasswordHidden,
                decoration: _inputDecoration('••••••••').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFFA0A0B0),
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordHidden = !_isPasswordHidden;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Input Konfirmasi Password
              _buildInputLabel('Confirm Password'),
              const SizedBox(height: 8),
              TextField(
                controller:
                    _confirmPasswordController, // Hubungkan controller konfirmasi password
                obscureText: _isConfirmPasswordHidden,
                decoration: _inputDecoration('••••••••').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isConfirmPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFFA0A0B0),
                    ),
                    onPressed: () {
                      setState(() {
                        _isConfirmPasswordHidden = !_isConfirmPasswordHidden;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 35),

              // Tombol Utama Sign Up -> Memanggil Firebase Auth Registrasi
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : _handleRegister, // Kunci tombol saat sedang loading
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Sign Up',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
              const SizedBox(height: 30),

              // Teks beralih kembali ke halaman Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun? ',
                    style: TextStyle(color: Color(0xFF75759E)),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(
                          context); // Kembali ke halaman Login tanpa menumpuk halaman baru
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: Color(0xFF8B5CF6),
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2D2A4A),
      ),
    );
  }

  InputDecoration _inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFFA0A0B0)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      filled: true,
      fillColor: Colors.transparent,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF75759E), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
      ),
    );
  }
}
