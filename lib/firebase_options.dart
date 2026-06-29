import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TINGGAL ISI DATA DI BAWAH INI SESUAI YANG ADA DI WEB FIREBASE CONSOLE KAMU
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBGT9UOl3A2_C6kphIRLc0UQ949wicbTLs',
    appId: '1:395225333549:android:330a4b6fc8565985719da4',
    messagingSenderId: '395225333549',
    projectId: 'project-akhir-promob',
    storageBucket: 'project-akhir.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBGT9UOl3A2_C6kphIRLc0UQ949wicbTLsS',
    appId: '1:395225333549:ios:330a4b6fc8565985719da4',
    messagingSenderId: '395225333549',
    projectId: 'project-akhir-promob',
    iosBundleId: 'com.example.moodplay',
    storageBucket: 'project-akhir.appspot.com',
  );
}
