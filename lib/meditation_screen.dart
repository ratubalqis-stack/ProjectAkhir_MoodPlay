import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart'; // <-- 1. IMPORT AUDIOPLAYERS

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  int _featuredDuration = 15;

  void _pickDuration() async {
    final int? selected = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Set Meditation Time',
              style: TextStyle(
                  color: Color(0xFF7E57C2), fontWeight: FontWeight.bold)),
          content: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [5, 10, 15, 20, 30, 60].map((mins) {
              return ChoiceChip(
                label: Text('$mins Min'),
                selected: _featuredDuration == mins,
                selectedColor: const Color(0xFF7E57C2).withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _featuredDuration == mins
                      ? const Color(0xFF7E57C2)
                      : Colors.black87,
                  fontWeight: _featuredDuration == mins
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
                onSelected: (bool selected) => Navigator.pop(context, mins),
              );
            }).toList(),
          ),
        );
      },
    );
    if (selected != null) setState(() => _featuredDuration = selected);
  }

  void _playMeditation(String title, int duration) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          ActiveMeditationDialog(title: title, durationInMinutes: duration),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Meditation',
            style: TextStyle(
                color: Color(0xFF7E57C2), fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // --- CARD FEATURED ---
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    child: SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset('assets/meditation_featured.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: Colors.purple.shade50)),
                          Container(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6)
                              ]))),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('FEATURED',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.5)),
                                const Text('Morning Serenity',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _pickDuration,
                          icon: const Icon(Icons.access_time,
                              size: 18, color: Color(0xFF7E57C2)),
                          label: Text('$_featuredDuration MIN',
                              style: const TextStyle(
                                  color: Color(0xFF7E57C2),
                                  fontWeight: FontWeight.bold)),
                        ),
                        ElevatedButton(
                          onPressed: () => _playMeditation(
                              'Morning Serenity', _featuredDuration),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7E57C2),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Play Session'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // --- LIST ---
            _buildMeditationTrackItem('Quick Mind Check', 'Reset in five.', 5,
                'CALM', Icons.water_drop_outlined, const Color(0xFF4DB6AC)),
            const SizedBox(height: 16),
            _buildMeditationTrackItem('Focus Flow', 'Stay productive.', 10,
                'FOCUS', Icons.wb_sunny_outlined, const Color(0xFFFFB74D)),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF7E57C2),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Journal'),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Pet'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildMeditationTrackItem(String title, String sub, int dur,
      String tag, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: color)),
          const SizedBox(width: 15),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(sub,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text('$dur MIN • $tag',
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7E57C2))),
            ]),
          ),
          IconButton(
              onPressed: () => _playMeditation(title, dur),
              icon: const Icon(Icons.play_circle_fill,
                  color: Color(0xFF7E57C2), size: 40)),
        ],
      ),
    );
  }
}

// === DIALOG MEDITASI YANG SUDAH DIPERBAGUS DAN DIBERI SUARA ===
class ActiveMeditationDialog extends StatefulWidget {
  final String title;
  final int durationInMinutes;

  const ActiveMeditationDialog({
    super.key,
    required this.title,
    required this.durationInMinutes,
  });

  @override
  State<ActiveMeditationDialog> createState() => _ActiveMeditationDialogState();
}

class _ActiveMeditationDialogState extends State<ActiveMeditationDialog> {
  late int _remainingSeconds;
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer(); // <-- Instansiasi AudioPlayer

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationInMinutes * 60;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        await _playCompletionSound(); // <-- Panggil fungsi suara saat habis
        if (mounted) {
          Navigator.of(context).pop();
          _showCompletionSnackBar();
        }
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  // Fungsi untuk memutar suara lonceng/selesai
  Future<void> _playCompletionSound() async {
    try {
      // Pastikan kamu punya file lonceng/notif di assets/audio/bell.mp3
      // Atau bisa pakai URL online sementara untuk testing seperti di bawah ini:
      await _audioPlayer.play(UrlSource(
          'https://assets.mixkit.co/active_storage/sfx/2568/2568-84.wav'));
    } catch (e) {
      debugPrint("Gagal memutar suara: $e");
    }
  }

  void _showCompletionSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sesi "${widget.title}" telah selesai! 🎉'),
        backgroundColor: const Color(0xFF7E57C2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose(); // <-- Wajib dispose player agar tidak memori bocor
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final totalSeconds = widget.durationInMinutes * 60;

    // Perhitungan progress lingkaran (0.0 sampai 1.0)
    final progress = _remainingSeconds / totalSeconds;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1B4B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tarik napas, hembuskan perlahan...',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 32),

            // --- TIMER BULAT MINIMALIS ---
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 160,
                  width: 160,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: Colors.purple.shade50,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFF7E57C2)),
                  ),
                ),
                Text(
                  '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7E57C2),
                    fontFeatures: [
                      FontFeature.tabularFigures()
                    ], // Supaya angka tidak bergeser saat berganti
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- TOMBOL BERHENTI ---
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text(
                  'Hentikan Sesi',
                  style: TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
