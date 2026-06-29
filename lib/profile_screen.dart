import 'package:flutter/material.dart';
import 'notification_schedule_screen.dart';
import 'services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. HEADER PROFIL (Avatar dan Nama Pengguna Dinamis)
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF7E57C2),
                        shape: BoxShape.circle,
                      ),
                      child: const CircleAvatar(
                        radius: 50,
                        backgroundColor: Color(0xFFF3EFFF),
                        child: Icon(Icons.person_rounded,
                            size: 55, color: Color(0xFF7E57C2)),
                      ),
                    ),
                    Container(
                      height: 32,
                      width: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7E57C2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Mengambil nama pengguna secara realtime/async dari AuthService
                FutureBuilder<String>(
                  future: AuthService().getCurrentUserName(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF7E57C2),
                        ),
                      );
                    }
                    // Jika data kosong atau error (misal login guest), tampilkan 'Vania' atau 'Guest'
                    final userName = snapshot.data ?? 'Vania';
                    return Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D2A4A),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pengguna Setia Mood Play ✨',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF75759E),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // 2. CARD RINGKASAN STATISTIK (Mood & Pet Status)
          const Text(
            'Rangkuman Kamu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D2A4A),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Kolom Status Mood Dominan
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFFFFF0E0).withOpacity(0.5)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.wb_sunny_outlined, color: Color(0xFFE08244)),
                      SizedBox(height: 12),
                      Text(
                        'Dominan Mood',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF75759E)),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Senang (75%)',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D2A4A)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Kolom Tingkat Adopsi Pet
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F0FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFFE8E2FF).withOpacity(0.5)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.pets_rounded, color: Color(0xFF7E57C2)),
                      SizedBox(height: 12),
                      Text(
                        'Level Pet kamu',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF75759E)),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Lvl 4 • Happy Cat',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D2A4A)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // 3. DAFTAR MENU PENGATURAN (List Tile Menu)
          const Text(
            'Pengaturan & Akun',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D2A4A),
            ),
          ),
          const SizedBox(height: 12),

          _buildMenuTile(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profil',
            subtitle: 'Ubah nama panggilan, foto, dan bio',
            onTap: () {},
          ),
          _buildMenuTile(
            icon: Icons.notifications_none_rounded,
            title: 'Jadwal Notifikasi',
            subtitle: 'Atur jam pengingat meditasi & jurnal',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const NotificationScheduleScreen()),
              );
            },
          ),
          _buildMenuTile(
            icon: Icons.history_edu_rounded,
            title: 'Riwayat Jurnal',
            subtitle: 'Lihat kembali coretan refleksi masa lalu',
            onTap: () {},
          ),
          _buildMenuTile(
            icon: Icons.shield_outlined,
            title: 'Keamanan & Privasi',
            subtitle: 'Data curhat dan jurnal kamu aman',
            onTap: () {},
          ),

          const SizedBox(height: 16),

          // Tombol Keluar / Logout terintegrasi Firebase
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            child: TextButton.icon(
              onPressed: () async {
                // Menampilkan dialog konfirmasi logout biar aman
                showDialog(
                  context: context,
                  builder: (BuildContext dialogContext) {
                    return AlertDialog(
                      title: const Text('Keluar Akun'),
                      content: const Text(
                          'Apakah kamu yakin ingin keluar dari MoodPlay?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Batal',
                              style: TextStyle(color: Colors.grey)),
                        ),
                        TextButton(
                          onPressed: () async {
                            Navigator.pop(dialogContext);
                            await AuthService().signOut();
                            // Catatan: StreamBuilder di main.dart akan mendeteksi session hilang
                            // dan otomatis me-redirect aplikasi kembali ke halaman LoginScreen secara instan!
                          },
                          child: const Text('Keluar',
                              style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    );
                  },
                );
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                foregroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Keluar Akun',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }

  // Helper Widget untuk membuat baris menu opsi yang rapi
  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withOpacity(0.02)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9FC),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF7E57C2), size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D2A4A),
              fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF9E9EBC), fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: Color(0xFF9E9EBC)),
        onTap: onTap,
      ),
    );
  }
}
