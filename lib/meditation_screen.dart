import 'dart:async';
import 'dart:ui'; // Diperlukan untuk FontFeature.tabularFigures agar angka tidak bergeser
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  int _featuredDuration = 15;
  final TextEditingController _customTimeController = TextEditingController();

  void _pickDuration() async {
    final int? selected = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Set Meditation Time',
            style: TextStyle(
                color: Color(0xFF7E57C2), fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Durasi Cepat:',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              // REVISI: Durasi 5 jadi 1, durasi 10 jadi 5 sesuai permintaan
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [1, 5, 15, 20, 30, 60].map((mins) {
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
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Divider(),
              ),
              const Text(
                'Atur Waktu Kustom (Menit):',
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              // FITUR TAMBAHAN: Input Kustom untuk durasi bebas berapapun keinginan user
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customTimeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Misal: 3',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        suffixText: 'Min',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      final int? customMins =
                          int.tryParse(_customTimeController.text);
                      if (customMins != null && customMins > 0) {
                        _customTimeController.clear();
                        Navigator.pop(context, customMins);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Masukkan angka menit yang valid!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7E57C2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Terapkan'),
                  ),
                ],
              ),
            ],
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
  void dispose() {
    _customTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Meditation',
          style:
              TextStyle(color: Color(0xFF7E57C2), fontWeight: FontWeight.bold),
        ),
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
                    offset: const Offset(0, 4),
                  )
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
                          Image.asset(
                            'assets/meditation_featured.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: Colors.purple.shade50),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.6)
                                ],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FEATURED',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                Text(
                                  'Morning Serenity',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
                          label: Text(
                            '$_featuredDuration MIN',
                            style: const TextStyle(
                                color: Color(0xFF7E57C2),
                                fontWeight: FontWeight.bold),
                          ),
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
            // --- LIST TRACKS ---
            // REVISI: Quick Mind Check diubah menjadi 1 menit & Focus Flow menjadi 5 menit
            _buildMeditationTrackItem(
              'Quick Mind Check',
              'Reset in one minute.',
              1,
              'CALM',
              Icons.water_drop_outlined,
              const Color(0xFF4DB6AC),
            ),
            const SizedBox(height: 16),
            _buildMeditationTrackItem(
              'Focus Flow',
              'Stay productive.',
              5,
              'FOCUS',
              Icons.wb_sunny_outlined,
              const Color(0xFFFFB74D),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF7E57C2),
        unselectedItemColor: const Color(0xFF9E9EBC),
        showUnselectedLabels: true,
        currentIndex:
            0, // <--- Sesuaikan index ini dengan posisi menu Meditation/Home di app kamu (misal 0 jika di paling kiri)
        onTap: (index) {
          // LOGIKA PERPINDAHAN HALAMAN
          // Sesuaikan Navigator.push kamu dengan nama class file screen yang kamu miliki
          if (index == 0) {
            // Jika pencet Home / Meditasi, tetap di halaman ini atau ke HomeScreen utama
          } else if (index == 1) {
            // Contoh berpindah ke JournalScreen
            // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const JournalScreen()));
          } else if (index == 2) {
            // Contoh berpindah ke PetScreen
            // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PetScreen()));
          } else if (index == 3) {
            // Contoh berpindah ke ChatScreen
            // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ChatScreen()));
          } else if (index == 4) {
            // Contoh berpindah ke ProfileScreen
            // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), // Menggunakan ikon bergaris tipis
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons
                .assignment_outlined), // Ikon jurnal bergaris (mirip clipboard)
            activeIcon: Icon(Icons.assignment_rounded),
            label: 'Journal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons
                .favorite_border_rounded), // Menggunakan bentuk hati bergaris sesuai gambar kamu
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Pet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons
                .chat_bubble_outline_rounded), // Ikon chat bergaris berbentuk kotak
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(
                Icons.person_outline_rounded), // Ikon profil bergaris tipis
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildMeditationTrackItem(
    String title,
    String sub,
    int dur,
    String tag,
    IconData icon,
    Color color,
  ) {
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
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(sub,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Text(
                  '$dur MIN • $tag',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7E57C2),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _playMeditation(title, dur),
            icon: const Icon(Icons.play_circle_fill,
                color: Color(0xFF7E57C2), size: 40),
          ),
        ],
      ),
    );
  }
}

// === DIALOG MEDITASI YANG SUDAH DIPERBAGUS DAN DIBERI SUARA ALARM PENUH ===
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
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationInMinutes * 60;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      }

      // REVISI LOGIKA: Memastikan angka menyentuh 00:00 dengan pas sebelum alarm berbunyi
      if (_remainingSeconds == 0) {
        timer.cancel();
        await _playCompletionSound(); // Bunyi alarm tenang dimainkan
        if (mounted) {
          Navigator.of(context)
              .pop(); // Dialog otomatis menutup sendiri saat habis
          _showCompletionSnackBar(); // Muncul in-app notifikasi sukses
        }
      }
    });
  }

  // Fungsi untuk memutar suara lonceng tenang penanda selesai meditasi
  // Fungsi baru menggunakan Asset lokal (Offline)
  Future<void> _playCompletionSound() async {
    try {
      // audioplayers versi terbaru mendeteksi folder 'assets/' secara otomatis,
      // jadi kamu cukup menuliskan sub-foldernya saja setelahnya.
      await _audioPlayer.play(AssetSource('bell.mp3'));
    } catch (e) {
      debugPrint("Gagal memutar suara assets: $e");
    }
  }

  void _showCompletionSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sesi "${widget.title}" telah selesai! Sempurna. 🎉'),
        backgroundColor: const Color(0xFF7E57C2),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose(); // Mencegah kebocoran memori (memory leak)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final totalSeconds = widget.durationInMinutes * 60;
    final progress = totalSeconds > 0 ? _remainingSeconds / totalSeconds : 0.0;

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
                  color: Color(0xFF1E1B4B)),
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
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- TOMBOL BERHENTI MANUAL ---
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
