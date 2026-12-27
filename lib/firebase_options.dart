import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static const String apiKey =
      'AIzaSyAAKpKkAAefqX_Yvcw0ZsGPTBFykN7zy9w';
  static const String projectId = 'farah-fish-74a5f';
  static const String messagingSenderId = '53508478250';
  static const String storageBucket =
      'farah-fish-74a5f.firebasestorage.app';
  static const String webAppId = String.fromEnvironment('FIREBASE_APP_ID');

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      if (webAppId.isEmpty) {
        throw UnsupportedError('Firebase Web app ID is missing.');
      }
      return web;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Firebase web configuration is required before web synchronization.',
    );
  }

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: apiKey,
        appId: webAppId,
        authDomain: 'farah-fish-74a5f.firebaseapp.com',
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
      );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: apiKey,
    appId: '1:53508478250:android:2dfcc5d8ef26a13a977a53',
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket,
  );
}
