import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase web configuration must be supplied at build time.',
      );
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Firebase web configuration is required before web synchronization.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAAKpKkAAefqX_Yvcw0ZsGPTBFykN7zy9w',
    appId: '1:53508478250:android:2dfcc5d8ef26a13a977a53',
    messagingSenderId: '53508478250',
    projectId: 'farah-fish-74a5f',
    storageBucket: 'farah-fish-74a5f.firebasestorage.app',
  );
}
