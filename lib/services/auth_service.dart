import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. FUNGSI DAFTAR (REGISTER) - DISINKRONKAN DENGAN PET GAME
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Buat user di sistem Authentication
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Setelah berhasil daftar, simpan biodatanya ke Database Firestore
      // SINKRONISASI: Menambahkan field petXP awal agar game pet berjalan lancar
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': name,
        'email': email,
        'createdAt': Timestamp.now(),
        'petLevel': 4, // Modal awal level pet (p kecil)
        'petHappiness': 80, // Modal awal kebahagiaan pet (p kecil)
        'petXP':
            0, // KUNCI: Ditambahkan agar database tidak kosong saat kalkulasi XP!
        'currentMood': 'Senang', // Mood default aplikasi mindfulness
      });

      return userCredential;
    } catch (e) {
      rethrow; // Lempar error ke UI agar bisa ditampilkan sebagai pop-up
    }
  }

  // 2. FUNGSI MASUK (LOGIN)
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
          email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // 3. FUNGSI KELUAR (LOGOUT)
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // 4. FUNGSI AMBIL NAMA USER
  Future<String> getCurrentUserName() async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();

        if (doc.exists && doc.data() != null) {
          final data = doc.data() as Map<String, dynamic>;
          return data['name'] ?? 'Vania';
        }
      }
      return 'Vania';
    } catch (e) {
      return 'Vania';
    }
  }

  // 5. FUNGSI AMBIL MOOD USER
  Future<String> getCurrentUserMood() async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data() as Map<String, dynamic>;
          return data['currentMood'] ?? 'Senang';
        }
      }
      return 'Senang';
    } catch (e) {
      return 'Senang';
    }
  }

  // 6. FUNGSI AMBIL SNAPSHOT DATA USER
  Future<DocumentSnapshot> getCurrentUserDataSnapshot() async {
    final User? user = _auth.currentUser;
    if (user != null) {
      return await _firestore.collection('users').doc(user.uid).get();
    }
    throw Exception("User tidak ditemukan atau belum login");
  }
}
