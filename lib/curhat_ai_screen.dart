import 'package:flutter/material.dart';
import 'services/groq_service.dart';

class CurhatAiScreen extends StatefulWidget {
  const CurhatAiScreen({super.key});

  @override
  State<CurhatAiScreen> createState() => _CurhatAiScreenState();
}

class _CurhatAiScreenState extends State<CurhatAiScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'text':
          'Halo! Aku di sini siap mendengarkan apa pun cerita, keluh kesah, atau beban yang sedang kamu rasakan hari ini. Cerita aja, di sini tempat yang aman untukmu. ❤️'
    }
  ];

  final GroqService _groqService = GroqService();
  bool _isLoading = false;

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    // 1. Tambahkan pesan user ke dalam list chat
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true; // Nyalakan animasi loading (AI sedang mengetik)
    });

    // 2. Tembak API Groq melalui service
    final aiResponse = await _groqService.getAIResponse(text);

    // 3. Masukkan jawaban AI ke dalam list chat dan matikan loading
    setState(() {
      _messages.add({'role': 'ai', 'text': aiResponse});
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: AppBar(
        title: const Text(
          'Curhat AI',
          style:
              TextStyle(color: Color(0xFF7E57C2), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          // Bagian area pesan / chat history
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';

                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF7E57C2) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isUser ? 16 : 0),
                        bottomRight: Radius.circular(isUser ? 0 : 16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Text(
                      msg['text'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : const Color(0xFF2D2A4A),
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Indikator loading ketika AI sedang memikirkan jawaban
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF7E57C2)),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'AI sedang mengetik pesan...',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF75759E),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

          // Area ketikan input teks di bawah screen
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    maxLines:
                        null, // Membuat teks otomatis ke bawah jika panjang
                    decoration: InputDecoration(
                      hintText: 'Ketik keluh kesahmu di sini...',
                      hintStyle: const TextStyle(
                          color: Color(0xFFA0A0B0), fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF7E57C2),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 18),
                    onPressed: _isLoading
                        ? null
                        : _sendMessage, // Disable tombol saat sedang loading
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
