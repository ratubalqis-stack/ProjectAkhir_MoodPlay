import 'services/auth_service.dart'; // Pastikan import ini ada di paling atas file
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'calm_zone_screen.dart';
import 'breathing_screen.dart';
import 'relax_music_screen.dart';
import 'all_songs_screen.dart';
import 'journal_menu_screen.dart';
import 'reflection_journey_screen.dart';
import 'reflection_result_screen.dart';
import 'pet_room_screen.dart';
import 'rain_sound_screen.dart';
import 'notification_schedule_screen.dart';
import 'meditation_screen.dart';
import 'curhat_ai_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  int _journalSubPage = 0;
  int _journalMoodIndex = 0;
  String _journalUserNote = '';

  // Rasa tingkatan sub-halaman di Tab Home:
  // 0 = Menu Home Utama, 1 = Calm Zone, 2 = Breathing Exercise, 3 = Relax Music, 4 = All Songs
  int _homeSubPage = 0;

  void _onQuickAccessPressed(String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Membuka fitur: $featureName')),
    );
  }

  void _onSuggestionPressed(String suggestionName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Menjalankan fitur: $suggestionName')),
    );
  }

  // Router utama pengatur isi Body aplikasi sesuai Tab & Tingkat Sub-Page
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        if (_homeSubPage == 1) {
          return CalmZoneScreen(
            onFeaturePressed: (feature) {
              if (feature == 'Breathing Exercise') {
                setState(() => _homeSubPage = 2);
              } else if (feature == 'Relax Music') {
                setState(() => _homeSubPage = 3);
              } else if (feature == 'Rain Sound') {
                // Navigasi ke Rain Sound Screen secara full screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const RainSoundScreen()),
                );
              } else {
                _onQuickAccessPressed(feature);
              }
            },
          );
        } else if (_homeSubPage == 2) {
          return BreathingScreen(
            onFinish: () {
              setState(
                  () => _homeSubPage = 1); // Klik Selesai kembali ke Calm Zone
            },
          );
        } else if (_homeSubPage == 3) {
          return RelaxMusicScreen(
            onSeeAllPressed: () {
              setState(() => _homeSubPage = 4); // Buka halaman All Songs List
            },
          );
        } else if (_homeSubPage == 4) {
          return AllSongsScreen(
            onTrackSelected: (selectedTrack) {
              // Ketika lagu dari list dipilih, kembali ke player (level 3)
              setState(() {
                _homeSubPage = 3;
              });
            },
          );
        } else {
          return _buildHomeBody();
        }

      case 1:
        if (_journalSubPage == 1) {
          return ReflectionJourneyScreen(
            onSubmit: (moodIndex, userNote) {
              setState(() {
                _journalMoodIndex = moodIndex;
                _journalUserNote = userNote;
                _journalSubPage = 2;
              });
            },
            onBackPressed: () {
              setState(() => _journalSubPage = 0);
            },
          );
        } else if (_journalSubPage == 2) {
          return ReflectionResultScreen(
            moodIndex: _journalMoodIndex,
            userNote: _journalUserNote,
            onSuggestionPressed: _onSuggestionPressed,
            onBackPressed: () {
              setState(() => _journalSubPage = 0);
            },
          );
        } else {
          return JournalMenuScreen(
            onSelectJourney: () => setState(() => _journalSubPage = 1),
            onSelectResult: () => setState(() => _journalSubPage = 2),
          );
        }

      case 2:
        return const PetRoomScreen();

      case 3:
        // Menampilkan Laman Percakapan Curhat AI asli buatan kita
        return const CurhatAiScreen();

      case 4:
        // Menampilkan Laman Profile asli yang interaktif
        return const ProfileScreen();

      default:
        return Center(
          child: Text('Halaman Index: $_currentIndex'),
        );
    }
  }

  // Pengatur Judul AppBar otomatis secara dinamis
  String _getAppBarTitle() {
    if (_currentIndex == 0) {
      if (_homeSubPage == 1) return 'Calm Zone';
      if (_homeSubPage == 2) return 'Breathing';
      if (_homeSubPage == 3) return 'Relax Music';
      if (_homeSubPage == 4) return 'All Registered Songs';
      return 'Mood Play';
    }
    if (_currentIndex == 1) {
      if (_journalSubPage == 1) return 'Reflective Journey';
      if (_journalSubPage == 2) return 'Reflection Result';
      return 'Journal Center';
    }
    if (_currentIndex == 2)
      return ''; // Dikosongkan agar bersih sesuai request halaman PetRoom
    if (_currentIndex == 3) return 'Curhat AI';
    if (_currentIndex == 4) return 'Profile';
    return 'Mood Play';
  }

  @override
  Widget build(BuildContext context) {
    // Tombol back AppBar muncul jika sedang berada di dalam sub-halaman mana pun
    bool showBackButton = (_currentIndex == 1 && _journalSubPage != 0) ||
        (_currentIndex == 0 && _homeSubPage != 0);

    // KOREKSI: Sembunyikan AppBar jika berada di tab Pet Room (_currentIndex == 2) atau Curhat AI (_currentIndex == 3)
    bool hideAppBar = _currentIndex == 2 ||
        _currentIndex == 3 ||
        (_currentIndex == 1 && _journalSubPage != 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: hideAppBar
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: showBackButton
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Color(0xFF2D2A4A)),
                      onPressed: () {
                        setState(() {
                          if (_currentIndex == 0) {
                            if (_homeSubPage == 4) {
                              _homeSubPage =
                                  3; // Dari All Songs kembali ke Musik Player
                            } else if (_homeSubPage == 2 || _homeSubPage == 3) {
                              _homeSubPage =
                                  1; // Dari Breathing / Music kembali ke Calm Zone
                            } else {
                              _homeSubPage =
                                  0; // Dari Calm Zone kembali ke Home Utama
                            }
                          } else {
                            _journalSubPage =
                                0; // Kembali ke Menu Utama Journal
                          }
                        });
                      },
                    )
                  : null,
              title: Text(
                _getAppBarTitle(),
                style: const TextStyle(
                  color: Color(0xFF7E57C2),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Color(0xFF2D2A4A)),
                  onPressed: () {},
                ),
              ],
            ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            // Reset status kedalaman sub-halaman jika menekan tombol menu bawah lain
            if (index != 1) _journalSubPage = 0;
            if (index != 0) _homeSubPage = 0;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF7E57C2),
        unselectedItemColor: const Color(0xFFA0A0B0),
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: 'Journal'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border_rounded), label: 'Pet'),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded), label: 'Chat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  // Isi Komponen Tampilan Menu Utama Beranda (Home / Level 0)
  Widget _buildHomeBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Selamat Datang Dinamis
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // REVISI: Menggunakan String? agar sesuai dengan return type di AuthService
                  FutureBuilder<String?>(
                    future: AuthService().getCurrentUserName(),
                    builder: (context, snapshot) {
                      // Ambil data nama per user, jika loading/kosong tampilkan 'Vania'
                      final userName = snapshot.data ?? 'Vania';
                      return Text(
                        'Hi, $userName',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D2A4A)),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  const Text('Semangat hari ini!',
                      style: TextStyle(fontSize: 14, color: Color(0xFF75759E))),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded,
                    color: Color(0xFF2D2A4A), size: 28),
                onPressed: () {
                  // Jalur navigasi untuk pindah ke halaman jadwal notifikasi
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationScheduleScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Card Informasi Mood Dinamis dari Database
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8F0),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: const Color(0xFFFFF0E0).withOpacity(0.5)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() {
                    _currentIndex = 1;
                    _journalSubPage = 2;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Mood Hari Ini',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF75759E))),
                            const SizedBox(height: 6),
                            // REVISI: Menggunakan String? agar sesuai dengan return type di AuthService
                            FutureBuilder<String?>(
                              future: AuthService().getCurrentUserMood(),
                              builder: (context, snapshot) {
                                final userMood = snapshot.data ?? 'Senang';
                                return Text(
                                  userMood,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D2A4A)),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            const Text('Kamu terlihat baik hari ini!',
                                style: TextStyle(
                                    fontSize: 13, color: Color(0xFF75759E))),
                          ],
                        ),
                      ),
                      Image.asset(
                        'assets/cloud_smile.png',
                        height: 75,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.cloud_queue,
                                size: 70, color: Color(0xFFB39DDB)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Bagian Menu Akses Cepat (Quick Access)
          const Text('Quick Access',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D2A4A))),
          const SizedBox(height: 16),

          // Menu Curhat AI
          _buildQuickAccessCard(
            title: 'Curhat AI',
            backgroundColor: const Color(0xFFF3EFFF),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/robot_icon.png',
                  height: 45,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.smart_toy_outlined,
                      color: Color(0xFF7E57C2),
                      size: 40),
                ),
                const SizedBox(height: 8),
                const Text('Curhat AI',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFF2D2A4A))),
              ],
            ),
            onPressed: () {
              // Mengubah indeks agar langsung pindah ke tab Chat (CurhatAiScreen)
              setState(() {
                _currentIndex = 3;
              });
            },
          ),
          const SizedBox(height: 16),

          // Baris Grid Menu: Reflection Journey & Calm Zone
          Row(
            children: [
              Expanded(
                child: _buildQuickAccessCard(
                  title: 'Reflection Journey',
                  backgroundColor: const Color(0xFFFFF7F2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/book_icon.png',
                        height: 40,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.auto_stories_outlined,
                                color: Color(0xFFE08244), size: 35),
                      ),
                      const SizedBox(height: 10),
                      const Text('Reflection Journey',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D2A4A),
                              fontSize: 13)),
                    ],
                  ),
                  onPressed: () {
                    setState(() {
                      _currentIndex = 1;
                      _journalSubPage = 1;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),

              // Tombol Pemicu Membuka Halaman Calm Zone (Level Sub Page = 1)
              Expanded(
                child: _buildQuickAccessCard(
                  title: 'Calm Zone',
                  backgroundColor: const Color(0xFFEEF9F3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/leaf_icon.png',
                        height: 40,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.spa_outlined,
                                color: Color(0xFF4CAF50), size: 35),
                      ),
                      const SizedBox(height: 10),
                      const Text('Calm Zone',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D2A4A),
                              fontSize: 13)),
                    ],
                  ),
                  onPressed: () {
                    setState(() {
                      _homeSubPage =
                          1; // Mengarahkan isi body ke Calm Zone Screen
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Menu Pet Mood Dinamis dari Database per User
          FutureBuilder<DocumentSnapshot>(
            future: AuthService().getCurrentUserDataSnapshot(),
            builder: (context, snapshot) {
              int level = 4;
              int happiness = 80;

              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>?;
                if (data != null) {
                  level = data['petLevel'] ?? 4;
                  happiness = data['petHappiness'] ?? 80;
                }
              }

              return _buildQuickAccessCard(
                title: 'Pet Mood',
                backgroundColor: const Color(0xFFF3F0FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Pet Mood',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF5E35B1))),
                          const SizedBox(height: 4),
                          const Text('Happy Cat',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D2A4A))),
                          const SizedBox(height: 4),
                          Text('Level $level • Happiness $happiness%',
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF75759E))),
                        ],
                      ),
                    ),
                    Image.asset(
                      'assets/happy_cat.png',
                      height: 65,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.pets,
                          size: 50,
                          color: Color(0xFF7E57C2)),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: Color(0xFF7E57C2), size: 16),
                  ],
                ),
                onPressed: () {
                  setState(() {
                    _currentIndex = 2;
                  });
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard({
    required String title,
    required Widget child,
    required Color backgroundColor,
    required VoidCallback onPressed,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: Padding(
            padding: padding,
            child: SizedBox(
              height: padding == const EdgeInsets.all(16) ? 105 : null,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
