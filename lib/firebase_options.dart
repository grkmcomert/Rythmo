import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// google-services.json ve GoogleService-Info.plist dosyalarındaki değerlerden üretildi.
/// (Firebase API anahtarları gizli bilgi değildir; güvenlik Firestore kurallarındadır.)
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.iOS) return ios;
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDDm8fGTBLkHCz243tVi_iiDpKspUdPM2Q',
    appId: '1:425067185571:android:a719fc2df3886f9550c616',
    messagingSenderId: '425067185571',
    projectId: 'rythmo-7ea78',
    storageBucket: 'rythmo-7ea78.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyClb5K1YWuJhlr0sSnLzXn-soYo1dsLzaU',
    appId: '1:425067185571:ios:03df20c925fbed8d50c616',
    messagingSenderId: '425067185571',
    projectId: 'rythmo-7ea78',
    storageBucket: 'rythmo-7ea78.firebasestorage.app',
    iosBundleId: 'com.grkmcomert.rythmo',
  );
}
