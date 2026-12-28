// مأخوذ من ملفات إعداد Firebase (أمر flutterfire configure يعيد توليده)
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) return ios;
    throw UnsupportedError('Firebase is set up for Android and iOS only');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAPZ_Pv1HsMHyGyaX5U--H3KR9DbSP8cpE',
    appId: '1:387121672537:android:977cb51fb2dc6691cedc48',
    messagingSenderId: '387121672537',
    projectId: 'qimmah-2eaa5',
    storageBucket: 'qimmah-2eaa5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBZOly7_6l6kxAN7h0JUpoXvPqsD_J9Zko',
    appId: '1:387121672537:ios:6374bd95a2f4055fcedc48',
    messagingSenderId: '387121672537',
    projectId: 'qimmah-2eaa5',
    storageBucket: 'qimmah-2eaa5.firebasestorage.app',
    iosBundleId: 'com.Dhay-Qimmah',
  );
}
