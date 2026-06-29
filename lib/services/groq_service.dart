import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  // Masukkan API Key Groq aktif milikmu (gsk_...)
  final String _apiKey =
      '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';
  final String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  Future<String> getAIResponse(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type':
              'application/json; charset=UTF-8', // Ditambahkan charset agar aman dari karakter aneh
        },
        body: jsonEncode({
          // Menggunakan versi terbaru & terbaik yang didukung penuh oleh Groq saat ini
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {
              'role': 'system',
              'content':
                  'Kamu adalah seorang konselor psikologi atau teman curhat AI yang ramah, hangat, penuh empati, dan suportif. Dengarkan keluh kesah pengguna dengan baik, berikan validasi emosi mereka, dan berikan saran atau respons yang menenangkan menggunakan Bahasa Indonesia yang santun namun akrab.'
            },
            {
              'role': 'user',
              'content': userMessage,
            }
          ],
          'temperature': 0.7,
          // Menghapus parameter opsional yang berpotensi memicu error 400 jika tidak didukung model tertentu
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(
            response.bodyBytes)); // Decode UTF-8 agar emotikon/aksen aman
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        // Jika masih error, print ini di debug console untuk melacak penyebab aslinya
        print("Groq Error Log: ${response.body}");
        return 'Maaf ya, aku sedang sedikit kurang sehat untuk merespons. Coba kirim pesan lagi sebentar ya... (Error: ${response.statusCode})';
      }
    } catch (e) {
      print("Catch Error Log: $e");
      return 'Koneksi kita terputus sebentar. Pastikan internetmu aktif ya, aku siap mendengarkan curhatmu lagi.';
    }
  }
}
