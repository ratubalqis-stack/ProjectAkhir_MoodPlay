import 'package:flutter/material.dart';
import 'dart:async';
import 'notification_helper.dart';

class NotificationScheduleScreen extends StatefulWidget {
  const NotificationScheduleScreen({super.key});

  @override
  State<NotificationScheduleScreen> createState() =>
      _NotificationScheduleScreenState();
}

class _NotificationScheduleScreenState
    extends State<NotificationScheduleScreen> {
  Timer? _timer;
  final NotificationManager _manager = NotificationManager();

  @override
  void initState() {
    super.initState();
    // Update layar setiap menit agar hitungan mundurnya bergerak
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Fungsi untuk mengubah durasi menjadi format "Sisa X hari Y jam Z menit"
  String _formatTimeLeft(DateTime targetTime) {
    final now = DateTime.now();
    final difference = targetTime.difference(now);

    if (difference.isNegative) {
      return "Waktunya muncul!";
    }

    int days = difference.inDays;
    int hours = difference.inHours % 24;
    int minutes = difference.inMinutes % 60;

    String result = "Sisa ";
    if (days > 0) result += "$days hari ";
    if (hours > 0) result += "$hours jam ";
    if (minutes > 0) result += "$minutes menit";
    if (days == 0 && hours == 0 && minutes == 0)
      result += "kurang dari 1 menit";

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF7E57C2)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Jadwal Notifikasi',
          style:
              TextStyle(color: Color(0xFF7E57C2), fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: _manager.schedules.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final notif = _manager.schedules[index];

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      notif.imagePath,
                      width: 45,
                      height: 45,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image, color: Colors.grey),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        notif.message,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF2D2A4A),
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const Divider(
                    height: 24, thickness: 1, color: Color(0xFFF0F0F5)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Akan muncul dalam:',
                      style: TextStyle(fontSize: 12, color: Color(0xFF75759E)),
                    ),
                    Text(
                      _formatTimeLeft(notif.nextTriggerTime),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(
                              0xFFE08244)), // Warna orange untuk alert waktu
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Tombol Preview untuk menguji tampilan Notifikasi Top Banner
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7E57C2),
                      side: const BorderSide(color: Color(0xFF7E57C2)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      NotificationManager.showTopNotification(context, notif);
                    },
                    child: const Text('Tes Munculkan Notifikasi'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
