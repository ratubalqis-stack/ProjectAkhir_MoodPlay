import 'package:flutter/material.dart';
import 'meditation_screen.dart'; // Pastikan untuk mengimport file baru ini

class CalmZoneScreen extends StatelessWidget {
  final Function(String) onFeaturePressed;

  const CalmZoneScreen({super.key, required this.onFeaturePressed});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        children: [
          // Grid 2x2 untuk fitur relaksasi
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.05,
            children: [
              _buildCalmCard(
                title: 'Breathing\nExercise',
                iconPath: 'assets/breathing_icon.png',
                backgroundColor: const Color(0xFFE8F5E9),
                onTap: () => onFeaturePressed('Breathing Exercise'),
              ),
              _buildCalmCard(
                title: 'Relax Music',
                iconPath: 'assets/music_icon.png',
                backgroundColor: const Color(0xFFF3EFFF),
                onTap: () => onFeaturePressed('Relax Music'),
              ),
              _buildCalmCard(
                title: 'Rain Sound',
                iconPath: 'assets/rain_icon.png',
                backgroundColor: const Color(0xFFE3F2FD),
                onTap: () => onFeaturePressed('Rain Sound'),
              ),
              _buildCalmCard(
                title: 'Meditation',
                iconPath: 'assets/meditation_icon.png',
                backgroundColor: const Color(0xFFFFFDE7),
                onTap: () {
                  // Memicu callback bawaan jika diperlukan untuk state luar
                  onFeaturePressed('Meditation');

                  // Berpindah langsung ke halaman MeditationScreen secara full screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MeditationScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Kartu Daily Streak di bawah grid
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black.withOpacity(0.05)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3E0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department,
                    color: Color(0xFFFF9800),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Daily Streak',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D2A4A),
                        ),
                      ),
                      Text(
                        'Kamu sudah relaksasi 3 hari!!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF75759E),
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  '3',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2A4A),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.water_drop,
                  color: Color(0xFFFF9800),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalmCard({
    required String title,
    required String iconPath,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                iconPath,
                width: 50,
                height: 50,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.spa, size: 40, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D2A4A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
