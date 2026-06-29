import 'package:flutter/material.dart';
import 'relax_music_screen.dart';

class AllSongsScreen extends StatefulWidget {
  final Function(MusicTrack) onTrackSelected;

  const AllSongsScreen({super.key, required this.onTrackSelected});

  @override
  State<AllSongsScreen> createState() => _AllSongsScreenState();
}

class _AllSongsScreenState extends State<AllSongsScreen> {
  // DAFTAR LAGU SUDAH DISAMAKAN 100% DENGAN RELAX_MUSIC_SCREEN
  final List<MusicTrack> _playlist = [
    MusicTrack(
      title: 'Morning Mindfulness',
      durationText: '15 Menit',
      imagePath: 'assets/morning.png', // Disamakan menjadi assets/morning.png
      audioPath: 'morning.mp3',
      category: 'MINDFULNESS',
    ),
    MusicTrack(
      title: 'Rain Sound',
      durationText: '20 MIN',
      imagePath: 'assets/rain_sound.png', // Sudah cocok
      audioPath: 'rain.mp3',
      category: 'DEEP FOCUS',
    ),
    MusicTrack(
      title: 'Ocean Waves',
      durationText: '10 MIN',
      imagePath: 'assets/ocean.png', // Disamakan menjadi assets/ocean.png
      audioPath: 'ocean.mp3',
      category: 'RELAXATION',
    ),
  ];

  List<MusicTrack> _filteredSongs = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredSongs = _playlist;
  }

  void _filterSongs(String query) {
    setState(() {
      _filteredSongs = _playlist
          .where((song) =>
              song.title.toLowerCase().contains(query.toLowerCase()) ||
              song.category.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _filterSongs,
              decoration: const InputDecoration(
                hintText: 'Cari lagu atau kategori...',
                hintStyle: TextStyle(color: Color(0xFFA0A0B0)),
                prefixIcon: Icon(Icons.search, color: Color(0xFF7E57C2)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Total Lagu (${_filteredSongs.length})',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF75759E)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _filteredSongs.isEmpty
              ? const Center(child: Text('Lagu tidak ditemukan'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  itemCount: _filteredSongs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final song = _filteredSongs[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.black.withOpacity(0.02)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              song.imagePath,
                              width: 55,
                              height: 55,
                              fit: BoxFit.cover,
                              // Menambahkan errorBuilder agar jika gambar bermasalah tidak merusak UI aplikasi
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 55,
                                height: 55,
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
                                Text(song.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                Text('${song.durationText} • ${song.category}',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.play_circle_fill,
                                color: Color(0xFF8B5CF6), size: 32),
                            onPressed: () {
                              widget.onTrackSelected(song);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
