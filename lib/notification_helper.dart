import 'package:flutter/material.dart';
import 'dart:async';

// --- MODEL DATA NOTIFIKASI ---
class AppNotification {
  final String message;
  final String imagePath;
  DateTime nextTriggerTime;

  AppNotification({
    required this.message,
    required this.imagePath,
    required this.nextTriggerTime,
  });
}

// --- MANAJER JADWAL NOTIFIKASI ---
class NotificationManager {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal() {
    _initializeSchedules();
  }

  List<AppNotification> schedules = [];

  void _initializeSchedules() {
    final now = DateTime.now();

    // Logika Jam 6 Sore (18:00)
    DateTime next6PM = DateTime(now.year, now.month, now.day, 18, 0);
    if (now.isAfter(next6PM)) {
      next6PM = next6PM
          .add(const Duration(days: 1)); // Jika sudah lewat jam 6, set ke besok
    }

    schedules = [
      AppNotification(
        message: 'Jangan kunci stang motor kamu dan parkir yang rapi yaa !',
        imagePath: 'assets/notif_cat.png',
        nextTriggerTime: next6PM,
      ),
      AppNotification(
        message:
            'Jangan lupa untuk selalu kunci pintu pagar di malam hari yaa !',
        imagePath: 'assets/notif_cloud.png',
        nextTriggerTime: next6PM,
      ),
      AppNotification(
        message: 'Jangan lupa cek Token Listrik kamu yaaa !',
        imagePath: 'assets/notif_headphone.png',
        nextTriggerTime:
            now.add(const Duration(days: 5)), // Set 5 hari dari sekarang
      ),
    ];
  }

  // --- FUNGSI MEMUNCULKAN BANNER DARI ATAS ---
  static void showTopNotification(BuildContext context, AppNotification notif) {
    OverlayState overlayState = Overlay.of(context);
    OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50.0, // Jarak dari atas layar
        left: 20.0,
        right: 20.0,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(
                  0xFFF9F9FC), // Warna background notif sesuai gambarmu
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Image.asset(
                  notif.imagePath,
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.notifications, color: Color(0xFF7E57C2)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    notif.message,
                    style: const TextStyle(
                      color: Color(0xFF2D2A4A),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);

    // Hilangkan notifikasi secara otomatis setelah 4 detik
    Future.delayed(const Duration(seconds: 4), () {
      overlayEntry.remove();
    });
  }
}
