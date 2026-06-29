import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class RainSoundScreen extends StatefulWidget {
  const RainSoundScreen({super.key});

  @override
  State<RainSoundScreen> createState() => _RainSoundScreenState();
}

class _RainSoundScreenState extends State<RainSoundScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 0.8; // Default volume 80%

  // Daftar Audio Hujan
  final List<Map<String, String>> _playlist = [
    {'title': 'Forest Rain', 'file': 'forest_rain.mp3'},
    {'title': 'Gentle Storm', 'file': 'gentle_storm (2).mp3'},
    {'title': 'Tent Rain', 'file': 'tent_rain.mp3'},
    {'title': 'Heavy Rain', 'file': 'heavy_rain.mp3'},
  ];

  int _currentIndex = 0; // Track yang sedang aktif

  @override
  void initState() {
    super.initState();
    _setupAudio();
  }

  void _setupAudio() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });

    // Saat audio selesai, otomatis play yang berikutnya
    _audioPlayer.onPlayerComplete.listen((event) {
      _playNext();
    });
  }

  @override
  void dispose() {
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  // Fungsi Play/Pause
  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _playCurrentTrack();
    }
  }

  // Fungsi Memutar Track Saat Ini
  Future<void> _playCurrentTrack() async {
    await _audioPlayer.play(AssetSource(_playlist[_currentIndex]['file']!));
    await _audioPlayer.setVolume(_volume);
  }

  // Fungsi Ganti Track ke spesifik index
  Future<void> _changeTrack(int index) async {
    setState(() {
      _currentIndex = index;
    });
    await _playCurrentTrack();
  }

  // Fungsi Next Track
  Future<void> _playNext() async {
    int nextIndex = (_currentIndex + 1) % _playlist.length;
    await _changeTrack(nextIndex);
  }

  // Fungsi Previous Track
  Future<void> _playPrevious() async {
    int prevIndex =
        (_currentIndex - 1) < 0 ? _playlist.length - 1 : _currentIndex - 1;
    await _changeTrack(prevIndex);
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D2A4A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Rain Soundscapes',
          style: TextStyle(
            color: Color(0xFF7E57C2),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          children: [
            // --- GAMBAR SAMPUL ---
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Image.asset(
                  'assets/rain_sound.png',
                  width: 250,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 250,
                      height: 250,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF89F7FE), Color(0xFF66A6FF)],
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.cloudy_snowing,
                            size: 80, color: Colors.white),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),

            // --- JUDUL AUDIO SAAT INI ---
            Text(
              _playlist[_currentIndex]['title']!,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2A4A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Immerse yourself in the relaxing sounds of rain.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF75759E)),
            ),
            const SizedBox(height: 32),

            // --- PROGRESS BAR ---
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF7E57C2),
                inactiveTrackColor: const Color(0xFF7E57C2).withOpacity(0.2),
                thumbColor: const Color(0xFF7E57C2),
                trackHeight: 6.0,
              ),
              child: Slider(
                min: 0,
                max: _duration.inSeconds.toDouble() > 0
                    ? _duration.inSeconds.toDouble()
                    : 1.0,
                value: _position.inSeconds
                    .toDouble()
                    .clamp(0, _duration.inSeconds.toDouble()),
                onChanged: (value) async {
                  final position = Duration(seconds: value.toInt());
                  await _audioPlayer.seek(position);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatTime(_position),
                      style: const TextStyle(
                          color: Color(0xFF75759E), fontSize: 12)),
                  Text(_formatTime(_duration),
                      style: const TextStyle(
                          color: Color(0xFF75759E), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // --- KONTROL PLAY/PAUSE/NEXT/PREV ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 40,
                  color: const Color(0xFF7E57C2),
                  icon: const Icon(Icons.skip_previous_rounded),
                  onPressed: _playPrevious,
                ),
                const SizedBox(width: 20),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF7E57C2),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7E57C2).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: IconButton(
                    iconSize: 56,
                    color: Colors.white,
                    icon: Icon(_isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded),
                    onPressed: _togglePlayPause,
                  ),
                ),
                const SizedBox(width: 20),
                IconButton(
                  iconSize: 40,
                  color: const Color(0xFF7E57C2),
                  icon: const Icon(Icons.skip_next_rounded),
                  onPressed: _playNext,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // --- ADJUST VOLUME ---
            Row(
              children: [
                const Icon(Icons.volume_down_rounded, color: Color(0xFF75759E)),
                Expanded(
                  child: Slider(
                    value: _volume,
                    min: 0.0,
                    max: 1.0,
                    activeColor: const Color(0xFF7E57C2).withOpacity(0.7),
                    inactiveColor: Colors.grey.shade300,
                    onChanged: (val) {
                      setState(() {
                        _volume = val;
                      });
                      _audioPlayer.setVolume(_volume);
                    },
                  ),
                ),
                const Icon(Icons.volume_up_rounded, color: Color(0xFF75759E)),
              ],
            ),
            const SizedBox(height: 24),

            // --- PLAYLIST SELECTIONS ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Available Sounds',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2A4A)),
              ),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _playlist.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                bool isSelected = _currentIndex == index;
                return ListTile(
                  onTap: () => _changeTrack(index),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  tileColor: isSelected
                      ? const Color(0xFF7E57C2).withOpacity(0.1)
                      : Colors.white,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF7E57C2)
                          : const Color(0xFFF3EFFF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSelected && _isPlaying
                          ? Icons.pause_rounded
                          : Icons.music_note_rounded,
                      color:
                          isSelected ? Colors.white : const Color(0xFF7E57C2),
                    ),
                  ),
                  title: Text(
                    _playlist[index]['title']!,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xFF7E57C2)
                          : const Color(0xFF2D2A4A),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.bar_chart_rounded,
                          color: Color(0xFF7E57C2))
                      : null,
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
