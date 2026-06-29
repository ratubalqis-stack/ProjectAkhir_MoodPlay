import 'package:flutter/material.dart';

class JournalMenuScreen extends StatelessWidget {
  final VoidCallback onSelectJourney;
  final VoidCallback onSelectResult;

  const JournalMenuScreen({
    super.key,
    required this.onSelectJourney,
    required this.onSelectResult,
  });

  @override
  Widget build(BuildContext context) {
    // Ditambahkan SingleChildScrollView agar aman dari error layout overflow di HP kecil
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Journal Menu',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D2A4A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pilih aktivitas jurnal yang ingin kamu lakukan atau lihat.',
            style: TextStyle(fontSize: 14, color: Color(0xFF75759E)),
          ),
          const SizedBox(height: 24),

          // Pilihan 1: Mulai Reflective Journey
          _buildMenuCard(
            title: 'Mulai Reflective Journey',
            subtitle: 'Isi kuesioner suasana hati dan ceritakan harimu',
            icon: Icons.auto_stories_outlined,
            iconColor: const Color(0xFFE08244),
            backgroundColor: const Color(0xFFFFF7F2),
            onTap: onSelectJourney,
          ),
          const SizedBox(height: 16),

          // Pilihan 2: Lihat Hasil Refleksi
          _buildMenuCard(
            title: 'Lihat Hasil Refleksi',
            subtitle: 'Analisis kondisi emosional dan saran untukmu',
            icon: Icons.analytics_outlined,
            iconColor: const Color(0xFF7E57C2),
            backgroundColor: const Color(0xFFF3EFFF),
            onTap: onSelectResult,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.02)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D2A4A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF75759E),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF2D2A4A),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
