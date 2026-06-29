import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart'; // Import package audio

// Model data diperbarui untuk menyertakan path audio
class MusicTrack {
  final String title;
  final String durationText;
  final String imagePath;
  final String audioPath; // Path file audio (contoh: 'audio/rain.mp3')
  final String category;
  bool isFavorite;

  MusicTrack({
    required this.title,
    required this.durationText,
    required this.imagePath,
    required this.audioPath,
    required this.category,
    this.isFavorite = false,
  });
}

class RelaxMusicScreen extends StatefulWidget {
  final VoidCallback onSeeAllPressed;

  const RelaxMusicScreen({super.key, required this.onSeeAllPressed});

  @override
  State<RelaxMusicScreen> createState() => _RelaxMusicScreenState();
}

class _RelaxMusicScreenState extends State<RelaxMusicScreen> {
  // Daftar lagu dengan path audio masing-masing
  // Catatan: audioplayers otomatis membaca dari folder 'assets/',
  // jadi cukup tulis nama foldernya jika ada di dalam assets, misal: 'audio/lagu1.mp3'
  final List<MusicTrack> _playlist = [
    MusicTrack(
      title: 'Morning Mindfulness',
      durationText: '15 Menit',
      imagePath: 'assets/morning.png', // Pastikan filenya ada di pubspec.yaml
      audioPath:
          'morning.mp3', // Cukup nama filenya saja karena berada langsung di root assets
      category: 'MINDFULNESS',
    ),
    MusicTrack(
      title: 'Rain Sound',
      durationText: '20 MIN',
      imagePath: 'assets/rain_sound.png',
      audioPath: 'rain.mp3', // Diubah dari 'audio/rain.mp3' menjadi 'rain.mp3'
      category: 'DEEP FOCUS',
    ),
    MusicTrack(
      title: 'Ocean Waves',
      durationText: '10 MIN',
      imagePath: 'assets/ocean.png',
      audioPath:
          'ocean.mp3', // Diubah dari 'audio/ocean.mp3' menjadi 'ocean.mp3'
      category: 'RELAXATION',
    ),
  ];

  late MusicTrack _currentTrack;

  // === VARIABEL AUDIO PLAYER ===
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero; // Durasi total lagu asli
  Duration _position = Duration.zero; // Posisi slider saat ini

  @override
  void initState() {
    super.initState();
    _currentTrack = _playlist[0];
    _setupAudioPlayer();
  }

  // Konfigurasi Audio Player
  void _setupAudioPlayer() async {
    // Dengarkan perubahan durasi total lagu
    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) setState(() => _duration = newDuration);
    });

    // Dengarkan perubahan posisi detik lagu yang sedang berjalan
    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) setState(() => _position = newPosition);
    });

    // Apa yang terjadi ketika lagu selesai? (Otomatis putar lagu selanjutnya)
    _audioPlayer.onPlayerComplete.listen((event) {
      _nextTrack();
    });

    // Muat lagu pertama ke memori (tanpa langsung diputar)
    await _audioPlayer.setSource(AssetSource(_currentTrack.audioPath));
  }

  @override
  void dispose() {
    _audioPlayer.dispose(); // Wajib dihapus agar tidak bocor memori
    super.dispose();
  }

  // Fungsi Play / Pause Audio Asli
  void _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume(); // Lanjutkan dari posisi terakhir
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  // Ganti lagu (Next / Previous / Klik dari List)
  Future<void> _changeTrack(MusicTrack track) async {
    await _audioPlayer.stop(); // Hentikan lagu sebelumnya

    setState(() {
      _currentTrack = track;
      _position = Duration.zero; // Reset slider
    });

    // Muat sumber suara lagu baru
    await _audioPlayer.setSource(AssetSource(track.audioPath));

    if (_isPlaying) {
      await _audioPlayer
          .resume(); // Langsung putar jika status sebelumnya sedang play
    }
  }

  void _nextTrack() {
    int currentIndex = _playlist.indexOf(_currentTrack);
    if (currentIndex < _playlist.length - 1) {
      _changeTrack(_playlist[currentIndex + 1]);
    } else {
      // Jika di lagu terakhir, kembali ke lagu pertama (Loop Playlist)
      _changeTrack(_playlist[0]);
    }
  }

  void _previousTrack() {
    int currentIndex = _playlist.indexOf(_currentTrack);
    if (currentIndex > 0) {
      _changeTrack(_playlist[currentIndex - 1]);
    } else {
      // Jika di lagu pertama, restart lagu
      _audioPlayer.seek(Duration.zero);
    }
  }

  // Format detik ke format MM:SS
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Gambar Sampul Besar (Hero)
          Container(
            width: double.infinity,
            height: 320,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              color: Colors.grey.shade300,
              image: DecorationImage(
                image: AssetImage(_currentTrack.imagePath),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) {},
              ),
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(32)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7)
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 24,
                  right: 24,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentTrack.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.access_time,
                                    color: Colors.white70, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  _currentTrack.durationText,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentTrack.isFavorite =
                                !_currentTrack.isFavorite;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _currentTrack.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 2. Slider Progress Bar (Terintegrasi Audio)
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF8B5CF6),
              inactiveTrackColor: const Color(0xFFE5E7EB),
              thumbColor: const Color(0xFF8B5CF6),
              trackHeight: 6.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8.0),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16.0),
            ),
            child: Slider(
              min: 0,
              max: _duration.inSeconds.toDouble() > 0
                  ? _duration.inSeconds.toDouble()
                  : 1.0,
              value: _position.inSeconds.toDouble().clamp(
                  0.0,
                  _duration.inSeconds.toDouble() > 0
                      ? _duration.inSeconds.toDouble()
                      : 1.0),
              onChanged: (value) async {
                final position = Duration(seconds: value.toInt());
                await _audioPlayer.seek(position); // Geser lagu ke titik slider
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(_position), // Detik saat ini
                    style: const TextStyle(
                        color: Color(0xFF75759E), fontSize: 12)),
                Text(_formatDuration(_duration), // Total durasi asli lagu
                    style: const TextStyle(
                        color: Color(0xFF75759E), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Tombol Kontrol
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded),
                iconSize: 36,
                color: const Color(0xFF4B5563),
                onPressed: _previousTrack,
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              IconButton(
                icon: const Icon(Icons.skip_next_rounded),
                iconSize: 36,
                color: const Color(0xFF4B5563),
                onPressed: _nextTrack,
              ),
            ],
          ),
          const SizedBox(height: 40),

          // 4. Sounds For You (Rekomendasi List)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sounds For You',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2A4A)),
              ),
              TextButton(
                onPressed: widget.onSeeAllPressed,
                child: const Text(
                  'SEE ALL',
                  style: TextStyle(
                      color: Color(0xFF8B5CF6),
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _playlist.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final track = _playlist[index];
              final isCurrent = _currentTrack == track;

              return InkWell(
                onTap: () => _changeTrack(track),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? const Color(0xFF8B5CF6).withOpacity(0.1)
                        : Colors.white,
                    border: Border.all(
                      color: isCurrent
                          ? const Color(0xFF8B5CF6)
                          : Colors.transparent,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          track.imagePath,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.music_note,
                                color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isCurrent
                                      ? const Color(0xFF8B5CF6)
                                      : const Color(0xFF2D2A4A)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${track.durationText} • ${track.category}',
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF75759E)),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isCurrent && _isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_fill,
                        color: isCurrent
                            ? const Color(0xFF8B5CF6)
                            : const Color(0xFFD1D5DB),
                        size: 32,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
