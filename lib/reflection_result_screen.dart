import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReflectionResultScreen extends StatefulWidget {
  final int moodIndex;
  final String userNote;
  final ValueChanged<String> onSuggestionPressed;
  final VoidCallback? onBackPressed;

  const ReflectionResultScreen({
    super.key,
    required this.moodIndex,
    required this.userNote,
    required this.onSuggestionPressed,
    this.onBackPressed,
  });

  @override
  State<ReflectionResultScreen> createState() => _ReflectionResultScreenState();
}

class _ReflectionResultScreenState extends State<ReflectionResultScreen> {
  late Map<String, dynamic> _displayData;
  bool _isFetchingHistory = false;

  @override
  void initState() {
    super.initState();
    // PRIORITAS UTAMA: Langsung pasang data dari parameter widget agar instan tampil tanpa delay database
    _displayData = {
      'moodIndex': widget.moodIndex,
      'userNote': widget.userNote,
      'createdAt': null, // Default ke 'Baru saja' terlebih dahulu
    };
    _fetchAndUpdateHistory();
  }

  Future<void> _fetchAndUpdateHistory() async {
    setState(() => _isFetchingHistory = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('reflections')
            .orderBy('createdAt', descending: true)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty && mounted) {
          final data = snapshot.docs.first.data();

          // Hanya update jika data dari Firestore memang sinkron dengan data yang baru diinput user
          if (data['moodIndex'] == widget.moodIndex) {
            setState(() {
              _displayData = {
                'moodIndex': data['moodIndex'] as int? ?? widget.moodIndex,
                'userNote': data['note'] as String? ?? widget.userNote,
                'createdAt': data['createdAt'],
              };
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching reflection history: $e');
    } finally {
      if (mounted) setState(() => _isFetchingHistory = false);
    }
  }

  Map<String, dynamic> _getReflectionData(int idx) {
    switch (idx) {
      case 0:
        return {
          'imageAsset': 'assets/cloud_smile.png',
          'title': 'Wah, kamu terlihat sangat bahagia!',
          'desc': 'Pertahankan energi positif ini.',
          'saran1': 'Bagikan ceritamu ke teman',
          'icon1': Icons.share_outlined,
          'iconBg1': const Color(0xFFFFF8E1),
          'iconColor1': const Color(0xFFFFB300),
          'saran2': 'Lakukan hobi favoritmu',
          'icon2': Icons.star_border_rounded,
          'iconBg2': const Color(0xFFE3F2FD),
          'iconColor2': const Color(0xFF1E88E5),
        };
      case 1:
        return {
          'imageAsset': 'assets/cloud_neutral.png',
          'title': 'Hari yang tenang dan stabil.',
          'desc': 'Waktu yang tepat untuk produktif atau bersantai.',
          'saran1': 'Tulis jurnal rasa syukur',
          'icon1': Icons.import_contacts_rounded,
          'iconBg1': const Color(0xFFE0F7FA),
          'iconColor1': const Color(0xFF00ACC1),
          'saran2': 'Jalan-jalan sore santai',
          'icon2': Icons.directions_walk_rounded,
          'iconBg2': const Color(0xFFF1F8E9),
          'iconColor2': const Color(0xFF7CB342),
        };
      case 2:
        return {
          'imageAsset': 'assets/cloud_sad.png',
          'title': 'Kamu sedang merasa sedih ya?',
          'desc': 'Wajar jika merasa seperti ini. Kamu tidak sendirian.',
          'saran1': 'Cerita ke orang terdekat',
          'icon1': Icons.chat_bubble_outline_rounded,
          'iconBg1': const Color(0xFFE8EAF6),
          'iconColor1': const Color(0xFF3F51B5),
          'saran2': 'Makan makanan kesukaanmu',
          'icon2': Icons.fastfood_outlined,
          'iconBg2': const Color(0xFFFFEBEE),
          'iconColor2': const Color(0xFFE53935),
        };
      case 3:
        return {
          'imageAsset': 'assets/cloud_angry.png',
          'title': 'Ada hal yang membuatmu kesal.',
          'desc': 'Tarik napas dalam-dalam dan beri waktu untuk tenang.',
          'saran1': 'Atur napas & meditasi',
          'icon1': Icons.air_rounded,
          'iconBg1': const Color(0xFFE0F2F1),
          'iconColor1': const Color(0xFF004D40),
          'saran2': 'Dengarkan musik santai',
          'icon2': Icons.headset_rounded,
          'iconBg2': const Color(0xFFFFF3E0),
          'iconColor2': const Color(0xFFF57C00),
        };
      case 4:
      default:
        return {
          'imageAsset': 'assets/cloud_tired.png',
          'title': 'Kamu terlihat lelah.',
          'desc': 'Ambil jeda sejenak dan beri dirimu istirahat.',
          'saran1': 'Istirahat sejenak',
          'icon1': Icons.timer_outlined,
          'iconBg1': const Color(0xFFE8F5E9),
          'iconColor1': const Color(0xFF2E7D32),
          'saran2': 'Dengarkan musik favorit',
          'icon2': Icons.music_note_outlined,
          'iconBg2': const Color(0xFFF3EFFF),
          'iconColor2': const Color(0xFF7E57C2),
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan nilai fallback dari widget jika map lokal belum terisi sempurna
    final resolvedMoodIndex =
        _displayData['moodIndex'] as int? ?? widget.moodIndex;
    final displayedNote =
        _displayData['userNote'] as String? ?? widget.userNote;
    final createdAt = _displayData['createdAt'];

    final currentData = _getReflectionData(resolvedMoodIndex);

    final createdAtText = createdAt != null && createdAt is Timestamp
        ? createdAt.toDate().toLocal().toString().split(' ').first
        : 'Baru saja';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2D2A4A), size: 20),
          onPressed: () {
            if (widget.onBackPressed != null) {
              widget.onBackPressed!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'Reflection Result',
          style: TextStyle(
              color: Color(0xFF7E57C2),
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          children: [
            if (_isFetchingHistory)
              const Padding(
                padding: EdgeInsets.only(bottom: 8.0),
                child: LinearProgressIndicator(
                    color: Color(0xFF7E57C2),
                    backgroundColor: Color(0xFFF3EFFF)),
              ),
            const SizedBox(height: 8),
            Center(
              child: Image.asset(
                currentData['imageAsset'],
                height: 130,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.cloud_queue,
                  size: 110,
                  color: Color(0xFFB39DDB),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF3EFFF),
                        borderRadius: BorderRadius.circular(100)),
                    child: const Text('Hasil Refleksi',
                        style: TextStyle(
                            color: Color(0xFF7E57C2),
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                  const SizedBox(height: 16),
                  Text(currentData['title'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D2A4A),
                          height: 1.3)),
                  const SizedBox(height: 12),
                  Text(currentData['desc'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF75759E), height: 1.5)),
                  const SizedBox(height: 18),
                  if (displayedNote.isNotEmpty) ...[
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Catatan Terbaru',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color:
                                    const Color(0xFF2D2A4A).withOpacity(0.7)))),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF7F3FF),
                          borderRadius: BorderRadius.circular(18)),
                      child: Text(displayedNote,
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: Color(0xFF424242))),
                    ),
                    const SizedBox(height: 12),
                    Align(
                        alignment: Alignment.centerRight,
                        child: Text('Diunggah: $createdAtText',
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF9E9E9E)))),
                    const SizedBox(height: 16),
                  ],
                  Divider(color: Colors.grey.withOpacity(0.15), thickness: 1),
                  const SizedBox(height: 16),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Text('SARAN UNTUKMU',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D2A4A).withOpacity(0.4),
                              letterSpacing: 0.8))),
                  const SizedBox(height: 14),
                  _buildSuggestionItem(
                    title: currentData['saran1'],
                    icon: currentData['icon1'],
                    iconBgColor: currentData['iconBg1'],
                    iconColor: currentData['iconColor1'],
                    onTap: () =>
                        widget.onSuggestionPressed(currentData['saran1']),
                  ),
                  const SizedBox(height: 12),
                  _buildSuggestionItem(
                    title: currentData['saran2'],
                    icon: currentData['icon2'],
                    iconBgColor: currentData['iconBg2'],
                    iconColor: currentData['iconColor2'],
                    onTap: () =>
                        widget.onSuggestionPressed(currentData['saran2']),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionItem({
    required String title,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            children: [
              Container(
                  width: 42,
                  height: 42,
                  decoration:
                      BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
                  child: Icon(icon, color: iconColor, size: 22)),
              const SizedBox(width: 16),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D2A4A)))),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.grey.withOpacity(0.35), size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
