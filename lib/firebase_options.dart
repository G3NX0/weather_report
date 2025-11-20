import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Firebase configuration adapted from your web config.
///
/// Saat ini dikonfigurasi khusus untuk platform web (Chrome).
/// Jika ingin berjalan di Android/iOS, sebaiknya jalankan
/// `flutterfire configure` dan perbarui file ini.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions belum dikonfigurasi untuk platform ini. '
      'Gunakan `flutterfire configure` untuk menambahkan konfigurasi '
      'Android/iOS/macOS.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDtL00cZOL11QHxuur2oNnOsexP1xgrHDA',
    appId: '1:1090816556722:web:e7e4d6eb7ac97a804e93ab',
    messagingSenderId: '1090816556722',
    projectId: 'weather-report-ac0d7',
    authDomain: 'weather-report-ac0d7.firebaseapp.com',
    storageBucket: 'weather-report-ac0d7.firebasestorage.app',
    measurementId: 'G-Q2YCRFPV7D',
  );
}

