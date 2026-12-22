import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

// Values match android/app/google-services.json (project homebite-8eba1).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError('HomeBite supports Android only.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCBGhJ1bdJtOD6OetBfuhfApjJQytDLPWg',
    appId: '1:999685714746:android:06e8810f7ad94cf6c55603',
    messagingSenderId: '999685714746',
    projectId: 'homebite-8eba1',
    storageBucket: 'homebite-8eba1.firebasestorage.app',
  );
}
