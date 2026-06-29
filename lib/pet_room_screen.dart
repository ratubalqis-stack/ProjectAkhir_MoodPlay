import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'dart:async';

class PetRoomScreen extends StatefulWidget {
  const PetRoomScreen({super.key});

  @override
  State<PetRoomScreen> createState() => _PetRoomScreenState();
}

class _PetRoomScreenState extends State<PetRoomScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late AnimationController _petAnimationController;

  String _currentAction = 'idle';
  String _statusText = 'Happy Cat sedang bersantai...';
  Timer? _actionTimer;

  @override
  void initState() {
    super.initState();
    // Durasi lebih cepat sedikit agar pantulan bola dan kunyahan lebih hidup
    _petAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _petAnimationController.dispose();
    _actionTimer?.cancel();
    super.dispose();
  }

  void _triggerAction(String action, String text, int happinessBonus,
      int xpBonus, Map<String, dynamic> data) {
    _actionTimer?.cancel();

    setState(() {
      _currentAction = action;
      _statusText = text;
    });

    _updateFirebase(happinessBonus, xpBonus, data);

    _actionTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _currentAction = 'idle';
          _statusText = 'Happy Cat sedang bersantai...';
        });
      }
    });
  }

  Future<void> _updateFirebase(
      int hapBonus, int xpBonus, Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user == null) return;

    int level = data['petLevel'] ?? 4;
    int happiness = data['petHappiness'] ?? 80;
    int xp = data['petXP'] ?? 0;

    int newHappiness = (happiness + hapBonus).clamp(0, 100);
    int newXP = xp + xpBonus;

    if (newXP >= 100) {
      level++;
      newXP -= 100;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('🎉 YEAY! Kucing kodinganmu naik ke Level $level!'),
            backgroundColor: Colors.green),
      );
    }

    await _firestore.collection('users').doc(user.uid).update({
      'petLevel': level,
      'petHappiness': newHappiness,
      'petXP': newXP,
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null)
      return const Scaffold(body: Center(child: Text('User tidak ditemukan.')));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      // Judul AppBar dihilangkan, hanya menyisakan ruang kosong transparan
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('users').doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists)
            return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>;
          int level = data['petLevel'] ?? 4;
          int happiness = data['petHappiness'] ?? 80;
          int xp = data['petXP'] ?? 0;

          double growthScale = 1.0 + ((level - 4) * 0.08);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
            child: Column(
              children: [
                _buildStatusCard(level, happiness, xp),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 24,
                          offset: const Offset(0, 8))
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                            color: const Color(0xFFF0F2F8),
                            borderRadius: BorderRadius.circular(16)),
                        child: Text(_statusText,
                            style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.black87)),
                      ),
                      const SizedBox(height: 50),

                      // KANVAS KUCING
                      AnimatedBuilder(
                        animation: _petAnimationController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: growthScale,
                            child: CustomPaint(
                              size: const Size(220, 220),
                              painter: UltraPetPainter(
                                animValue: _petAnimationController.value,
                                action: _currentAction,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 50),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _actionButton(Icons.restaurant, 'Feed', Colors.orange,
                              () {
                            _triggerAction('eating',
                                'Nyam nyam! Sedang makan.. 🍖', 10, 15, data);
                          }),
                          _actionButton(
                              Icons.sports_esports, 'Play', Colors.blue, () {
                            _triggerAction(
                                'playing',
                                'Lompat-lompat! Bermain bola.. ⚽',
                                20,
                                25,
                                data);
                          }),
                          _actionButton(
                              Icons.nights_stay, 'Sleep', Colors.purple, () {
                            _triggerAction('sleeping',
                                'Zzz.. Tidur di atas awan.. ☁️', 5, 10, data);
                          }),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(int level, int happiness, int xp) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 15,
                offset: const Offset(0, 5))
          ]),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                  backgroundColor: Color(0xFFFFF0E5),
                  radius: 26,
                  child: Icon(Icons.code_rounded, color: Colors.orange)),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Vector Mesh Pet',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text('Level $level (Murni Kode UI)',
                      style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500)),
                ],
              )
            ],
          ),
          const SizedBox(height: 20),
          _buildProgressBar(
              'Happiness', happiness / 100, Colors.orangeAccent, '$happiness%'),
          const SizedBox(height: 10),
          _buildProgressBar('XP Pet', xp / 100, Colors.purpleAccent, '$xp/100'),
        ],
      ),
    );
  }

  Widget _buildProgressBar(
      String label, double value, Color color, String textValue) {
    return Row(
      children: [
        SizedBox(
            width: 75,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(
            child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: Colors.grey[100],
                    color: color))),
        const SizedBox(width: 10),
        Text(textValue,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _actionButton(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return Column(
      children: [
        InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(30),
            child: CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 26))),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Colors.black87)),
      ],
    );
  }
}

// --- ENGINE CUSTOM PAINTER ULTRA DETAIL ---
class UltraPetPainter extends CustomPainter {
  final double animValue;
  final String action;

  UltraPetPainter({required this.animValue, required this.action});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    double bounceOffsetY = 0.0;
    double breatheScale = animValue * 3;

    if (action == 'playing') {
      bounceOffsetY =
          -math.sin(animValue * math.pi) * 35; // Lompat lebih tinggi
    } else if (action == 'sleeping') {
      breatheScale = animValue * 2;
    }

    final petCenter = Offset(centerX, centerY + bounceOffsetY);

    // 1. PROPERTI LATAR (Awan Tidur & Bayangan Lantai)
    if (action == 'sleeping') {
      _drawCloud(canvas, Offset(centerX, size.height - 10), animValue);
      _drawZzz(canvas, Offset(centerX + 60, centerY - 60), animValue);
    } else {
      final shadowPaint = Paint()..color = Colors.black.withOpacity(0.06);
      double shadowRadius = 70 - (bounceOffsetY.abs() * 0.4);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(centerX, size.height - 5),
              width: shadowRadius * 2,
              height: 16),
          shadowPaint);
    }

    // 2. EKOR KUCING (Di Belakang Badan)
    canvas.save();
    canvas.translate(
        petCenter.dx - 65, petCenter.dy + 30); // Titik pangkal ekor
    // Rotasi ekor. Bergoyang cepat saat main, goyang lambat saat idle, diam saat tidur.
    double tailWag = action == 'sleeping'
        ? 0.5
        : (action == 'playing'
            ? math.sin(animValue * math.pi * 2) * 0.4
            : math.sin(animValue * math.pi) * 0.2);
    canvas.rotate(tailWag);
    final tailPaint = Paint()
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..shader = _createGradient(const Offset(0, 0), Colors.amber.shade200,
          Colors.orange.shade700, 40);

    var tailPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-30, 20, -40, -20);
    canvas.drawPath(tailPath, tailPaint);
    canvas.restore();

    // 3. TELINGA KUCING
    final earPaint = Paint();
    var pathLeftEar = Path()
      ..moveTo(petCenter.dx - 65, petCenter.dy - 30)
      ..lineTo(petCenter.dx - 70, petCenter.dy - 95)
      ..lineTo(petCenter.dx - 20, petCenter.dy - 65)
      ..close();
    earPaint.shader = _createGradient(
        Offset(petCenter.dx - 50, petCenter.dy - 60),
        Colors.orange.shade300,
        Colors.orange.shade600,
        80);
    canvas.drawPath(pathLeftEar, earPaint);

    var pathRightEar = Path()
      ..moveTo(petCenter.dx + 65, petCenter.dy - 30)
      ..lineTo(petCenter.dx + 70, petCenter.dy - 95)
      ..lineTo(petCenter.dx + 20, petCenter.dy - 65)
      ..close();
    earPaint.shader = _createGradient(
        Offset(petCenter.dx + 50, petCenter.dy - 60),
        Colors.orange.shade300,
        Colors.orange.shade600,
        80);
    canvas.drawPath(pathRightEar, earPaint);

    final innerEarPaint = Paint()..color = const Color(0xFFFFB6C1);
    canvas.drawPath(
        Path()
          ..moveTo(petCenter.dx - 58, petCenter.dy - 35)
          ..lineTo(petCenter.dx - 63, petCenter.dy - 85)
          ..lineTo(petCenter.dx - 28, petCenter.dy - 60)
          ..close(),
        innerEarPaint);
    canvas.drawPath(
        Path()
          ..moveTo(petCenter.dx + 58, petCenter.dy - 35)
          ..lineTo(petCenter.dx + 63, petCenter.dy - 85)
          ..lineTo(petCenter.dx + 28, petCenter.dy - 60)
          ..close(),
        innerEarPaint);

    // 4. BADAN UTAMA
    final bodyPaint = Paint()
      ..shader = _createGradient(Offset(petCenter.dx - 20, petCenter.dy - 20),
          Colors.amber.shade100, Colors.orange.shade600, 100);
    canvas.drawOval(
        Rect.fromCenter(
            center: petCenter, width: 150, height: 140 + breatheScale),
        bodyPaint);

    // 5. CORAK GARIS DAHI (3 Garis)
    final stripePaint = Paint()
      ..color = Colors.orange.shade800.withOpacity(0.4)
      ..style = PaintingStyle.fill;
    canvas.drawPath(
        _createTriangle(Offset(petCenter.dx, petCenter.dy - 60), 10, 15),
        stripePaint); // Tengah
    canvas.drawPath(
        _createTriangle(Offset(petCenter.dx - 20, petCenter.dy - 55), 8, 12)
          ..transform(Matrix4.rotationZ(-0.2).storage),
        stripePaint); // Kiri
    canvas.drawPath(
        _createTriangle(Offset(petCenter.dx + 20, petCenter.dy - 55), 8, 12)
          ..transform(Matrix4.rotationZ(0.2).storage),
        stripePaint); // Kanan

    // 6. MATA & PIPI
    final eyePaint = Paint()..color = const Color(0xFF2C3E50);
    final leftEyePos =
        Offset(petCenter.dx - 28, petCenter.dy - 10 + (breatheScale * 0.3));
    final rightEyePos =
        Offset(petCenter.dx + 28, petCenter.dy - 10 + (breatheScale * 0.3));

    if (action == 'sleeping' || action == 'eating') {
      final closedEyePaint = Paint()
        ..color = const Color(0xFF2C3E50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5;
      double startAngle = action == 'sleeping'
          ? 0
          : math.pi; // Merem bawah saat tidur, merem atas bahagia saat makan
      canvas.drawArc(Rect.fromCircle(center: leftEyePos, radius: 8), startAngle,
          math.pi, false, closedEyePaint);
      canvas.drawArc(Rect.fromCircle(center: rightEyePos, radius: 8),
          startAngle, math.pi, false, closedEyePaint);
    } else {
      canvas.drawCircle(leftEyePos, 7.5, eyePaint);
      canvas.drawCircle(rightEyePos, 7.5, eyePaint);
      canvas.drawCircle(Offset(leftEyePos.dx - 2, leftEyePos.dy - 2), 2.5,
          Paint()..color = Colors.white);
      canvas.drawCircle(Offset(rightEyePos.dx - 2, rightEyePos.dy - 2), 2.5,
          Paint()..color = Colors.white);
    }

    final blushPaint = Paint()
      ..color = Colors.pinkAccent.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(
        Offset(petCenter.dx - 45, petCenter.dy + 5), 10, blushPaint);
    canvas.drawCircle(
        Offset(petCenter.dx + 45, petCenter.dy + 5), 10, blushPaint);

    // 7. HIDUNG & MULUT (Animasi Mengunyah)
    canvas.drawPath(
        Path()
          ..moveTo(petCenter.dx - 5, petCenter.dy + 2)
          ..lineTo(petCenter.dx + 5, petCenter.dy + 2)
          ..lineTo(petCenter.dx, petCenter.dy + 7)
          ..close(),
        Paint()..color = const Color(0xFFE74C3C));

    final mouthPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset(petCenter.dx - 5, petCenter.dy + 10),
            width: 10,
            height: 8),
        0,
        math.pi,
        false,
        mouthPaint);
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset(petCenter.dx + 5, petCenter.dy + 10),
            width: 10,
            height: 8),
        0,
        math.pi,
        false,
        mouthPaint);

    if (action == 'eating') {
      // Mulut terbuka saat makan berdasarkan frame animasi
      double mouthOpen = animValue > 0.5 ? 8.0 : 0.0;
      final openMouthPaint = Paint()
        ..color = const Color(0xFFE74C3C)
        ..style = PaintingStyle.fill;
      canvas.drawArc(
          Rect.fromCenter(
              center: Offset(petCenter.dx, petCenter.dy + 12),
              width: 8,
              height: mouthOpen),
          0,
          math.pi,
          true,
          openMouthPaint);
    }

    // 8. KAKI DEPAN (Paws)
    final pawPaint = Paint()
      ..shader = _createGradient(Offset(petCenter.dx, petCenter.dy + 60),
          Colors.amber.shade100, Colors.orange.shade400, 30);
    double pawOffsetY =
        action == 'playing' ? -15 : 0; // Kaki terangkat saat melompat main
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(petCenter.dx - 25, petCenter.dy + 65 + pawOffsetY),
            width: 22,
            height: 16),
        pawPaint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(petCenter.dx + 25, petCenter.dy + 65 + pawOffsetY),
            width: 22,
            height: 16),
        pawPaint);

    // 9. PROPERTI DEPAN (Makanan & Bola)
    if (action == 'eating') {
      _drawFoodBowl(canvas, Offset(centerX, size.height - 25));
    } else if (action == 'playing') {
      _drawBall(
          canvas,
          Offset(
              centerX + 60,
              centerY +
                  50 -
                  (math.sin(animValue * math.pi) *
                      60))); // Bola memantul mengikuti sinus
    }
  }

  // --- FUNGSI PEMBANTU MENGGAMBAR PROPERTI ---

  Shader _createGradient(
      Offset center, Color color1, Color color2, double radius) {
    return RadialGradient(
            colors: [color1, color2],
            center: const Alignment(-0.2, -0.2),
            radius: 0.8)
        .createShader(Rect.fromCircle(center: center, radius: radius));
  }

  Path _createTriangle(Offset center, double width, double height) {
    return Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx - (width / 2), center.dy - height)
      ..lineTo(center.dx + (width / 2), center.dy - height)
      ..close();
  }

  void _drawCloud(Canvas canvas, Offset center, double anim) {
    final cloudPaint = Paint()
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
    double breathe = anim * 2;
    canvas.drawCircle(
        Offset(center.dx - 40, center.dy + 10), 25 + breathe, cloudPaint);
    canvas.drawCircle(Offset(center.dx, center.dy), 35 + breathe, cloudPaint);
    canvas.drawCircle(
        Offset(center.dx + 40, center.dy + 10), 25 + breathe, cloudPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(center.dx, center.dy + 20),
                width: 120,
                height: 30),
            const Radius.circular(20)),
        cloudPaint);
  }

  void _drawZzz(Canvas canvas, Offset startPos, double anim) {
    // Membuat tulisan Z melayang ke atas dan memudar
    for (int i = 0; i < 3; i++) {
      double offsetY = anim * 40 + (i * 15);
      double opacity = (1.0 - anim).clamp(0.0, 1.0);
      TextPainter textPainter = TextPainter(
        text: TextSpan(
            text: 'Z',
            style: TextStyle(
                color: Colors.blueAccent.withOpacity(opacity),
                fontSize: 24 - (i * 4),
                fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
          canvas, Offset(startPos.dx + (i * 10), startPos.dy - offsetY));
    }
  }

  void _drawFoodBowl(Canvas canvas, Offset center) {
    // Mangkuk
    final bowlPaint = Paint()..color = Colors.redAccent.shade200;
    canvas.drawArc(Rect.fromCenter(center: center, width: 60, height: 40), 0,
        math.pi, true, bowlPaint);
    // Pinggiran mangkuk
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(center.dx, center.dy), width: 60, height: 12),
        Paint()..color = Colors.red.shade800);
    // Makanan cokelat
    final foodPaint = Paint()..color = Colors.brown.shade600;
    canvas.drawCircle(Offset(center.dx - 10, center.dy - 2), 6, foodPaint);
    canvas.drawCircle(Offset(center.dx + 10, center.dy - 4), 6, foodPaint);
    canvas.drawCircle(Offset(center.dx, center.dy - 6), 7, foodPaint);
  }

  void _drawBall(Canvas canvas, Offset center) {
    final ballPaint = Paint()
      ..shader = RadialGradient(
              colors: [Colors.lightBlueAccent, Colors.blue.shade800],
              center: const Alignment(-0.3, -0.3),
              radius: 0.8)
          .createShader(Rect.fromCircle(center: center, radius: 15));
    canvas.drawCircle(center, 15, ballPaint);
    // Garis pada bola
    final stripePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawArc(Rect.fromCenter(center: center, width: 20, height: 30),
        -math.pi / 4, math.pi, false, stripePaint);
  }

  @override
  bool shouldRepaint(covariant UltraPetPainter oldDelegate) {
    return oldDelegate.animValue != animValue || oldDelegate.action != action;
  }
}
