import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'reflection_result_screen.dart';

class ReflectionJourneyScreen extends StatefulWidget {
  final void Function(int moodIndex, String userNote) onSubmit;
  final VoidCallback? onBackPressed;

  const ReflectionJourneyScreen({
    super.key,
    required this.onSubmit,
    this.onBackPressed,
  });

  @override
  State<ReflectionJourneyScreen> createState() =>
      _ReflectionJourneyScreenState();
}

class _ReflectionJourneyScreenState extends State<ReflectionJourneyScreen> {
  int _selectedEmojiIndex = 0;
  final TextEditingController _storyController = TextEditingController();
  int _charCount = 0;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _emojis = [
    {'emoji': '😊', 'label': 'Senang', 'color': const Color(0xFFFFF4D4)},
    {'emoji': '😐', 'label': 'Biasa', 'color': const Color(0xFFFFEAD2)},
    {'emoji': '😢', 'label': 'Sedih', 'color': const Color(0xFFE3F2FD)},
    {'emoji': '😠', 'label': 'Marah', 'color': const Color(0xFFFFEBEE)},
    {'emoji': '😰', 'label': 'Cemas', 'color': const Color(0xFFF3EFFF)},
  ];

  @override
  void initState() {
    super.initState();
    _storyController.addListener(() {
      setState(() {
        _charCount = _storyController.text.length;
      });
    });
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _submitToDatabase() async {
    final noteText = _storyController.text.trim();

    if (noteText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Ceritakan sedikit perasaanmu hari ini ya...')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      // 1. Simpan ke Firestore dan tunggu hingga selesai
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('reflections')
            .add({
          'moodLabel': _emojis[_selectedEmojiIndex]['label'],
          'moodIndex': _selectedEmojiIndex,
          'note': noteText,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // 2. Jalankan fungsi callback onSubmit bawaan widget
      widget.onSubmit(_selectedEmojiIndex, noteText);

      // 3. Pindah halaman ke ReflectionResultScreen dengan parameter lengkap (onSuggestionPressed disertakan)
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReflectionResultScreen(
              moodIndex: _selectedEmojiIndex,
              userNote: noteText,
              onSuggestionPressed: (saranText) {
                // Aksi ketika salah satu item rekomendasi/saran diklik oleh user
                debugPrint('User memilih rekomendasi tindakan: $saranText');

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Membuka aktivitas: $saranText'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan ke database: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back, color: Color(0xFF673AB7), size: 24),
          onPressed: () {
            if (widget.onBackPressed != null) {
              widget.onBackPressed!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'Reflective Journey',
          style: TextStyle(
            color: Color(0xFF673AB7),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF673AB7)),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(),
            const SizedBox(height: 36),
            const Text(
              '1. Gimana perasaanmu hari ini?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2A4A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih emoji yang paling sesuai.',
              style: TextStyle(fontSize: 14, color: Color(0xFF75759E)),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(_emojis.length, (index) {
                final isSelected = _selectedEmojiIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedEmojiIndex = index;
                    });
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _emojis[index]['color'],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF673AB7)
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _emojis[index]['emoji'],
                            style: const TextStyle(fontSize: 30),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _emojis[index]['label'],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? const Color(0xFF673AB7)
                              : const Color(0xFF75759E),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 36),
            const Text(
              '2. Apa yang membuatmu merasa seperti itu?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D2A4A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ceritakan secara singkat ya...',
              style: TextStyle(fontSize: 14, color: Color(0xFF75759E)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.withOpacity(0.15)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _storyController,
                    maxLines: 6,
                    maxLength: 300,
                    style:
                        const TextStyle(color: Color(0xFF2D2A4A), fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'Tulis di sini...',
                      hintStyle: TextStyle(color: Color(0xFFA0A0B0)),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      '$_charCount/300',
                      style: const TextStyle(
                          color: Color(0xFFA0A0B0), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitToDatabase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF673AB7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Submit',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
              color: Color(0xFF673AB7), shape: BoxShape.circle),
          child: const Icon(Icons.check, color: Colors.white, size: 13),
        ),
        Container(
            width: 45,
            height: 2,
            color: const Color(0xFF673AB7).withOpacity(0.4)),
        _buildActiveDot(true),
        Container(
            width: 45,
            height: 2,
            color: const Color(0xFF673AB7).withOpacity(0.2)),
        _buildActiveDot(false),
        Container(
            width: 45,
            height: 2,
            color: const Color(0xFF673AB7).withOpacity(0.2)),
        _buildActiveDot(false),
      ],
    );
  }

  Widget _buildActiveDot(bool isActive) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF673AB7).withOpacity(isActive ? 0.6 : 0.3),
          width: 2,
        ),
      ),
      child: Center(
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFF673AB7).withOpacity(isActive ? 0.6 : 0.3),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
