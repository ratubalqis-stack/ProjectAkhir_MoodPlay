import 'dart:async';
import 'package:flutter/material.dart';

class BreathingScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const BreathingScreen({super.key, required this.onFinish});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  Timer? _timer;

  int _countdown = 4;
  bool _isInhaling = true; // true = Tarik Napas, false = Hembuskan Napas

  @override
  void initState() {
    super.initState();

    // Durasi 4 detik sesua dengan tempo hitungan mundur pernapasan
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    // Animasi perubahan skala lingkaran secara halus (1.0 ke 1.25)
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _startBreathingCycle();
  }

  void _startBreathingCycle() {
    // Mulai animasi membesar di fase pertama (Tarik Napas)
    _animationController.forward();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        if (_countdown > 1) {
          _countdown--;
        } else {
          // Ketika hitungan menyentuh angka 1, balikkan fase pernapasan
          _isInhaling = !_isInhaling;
          _countdown = 4; // Reset angka hitung mundur ke 4

          if (_isInhaling) {
            _animationController.forward(); // Lingkaran membesar
          } else {
            _animationController.reverse(); // Lingkaran mengecil
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 20),

            // Teks Petunjuk Atas
            const Text(
              'Tarik napas dalam, hembuskan perlahan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF75759E),
                fontWeight: FontWeight.w500,
              ),
            ),

            // AREA UTAMA: Simulasi Animasi Lingkaran
            ScaleTransition(
              scale: _scaleAnimation,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Lapis 1: Efek Pendaran Luar (Paling Transparan)
                  Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7E57C2).withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Lapis 2: Efek Gradasi Tengah
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7E57C2).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Lapis 3: Lingkaran Utama Berwarna Ungu Solid dengan Bayangan
                  Container(
                    width: 180,
                    height: 180,
                    decoration: const BoxDecoration(
                      color: Color(0xFF9575CD),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x337E57C2),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isInhaling ? 'Tarik Napas' : 'Hembuskan',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$_countdown',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bagian Bawah: Pesan dan Tombol Selesai
            Column(
              children: [
                const Text(
                  'Ulangi 4-6 kali untuk merasa lebih tenang.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF75759E),
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol Selesai Outlined Kustom
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: widget.onFinish,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Color(0xFFB39DDB), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Selesai',
                      style: TextStyle(
                        color: Color(0xFF7E57C2),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
