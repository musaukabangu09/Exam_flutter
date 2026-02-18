import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default Firebase configuration options for your app.
///
/// Configuration générée pour le projet: billeterie-app-c5800
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Configuration Web - À compléter avec vos vraies valeurs depuis Firebase Console
  // Allez dans Firebase Console > Paramètres du projet > Vos applications > Web
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyDemo-web-api-key-replace-this",
    appId: "1:000000000000:web:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "billeterie-app-c5800",
    authDomain: "billeterie-app-c5800.firebaseapp.com",
    storageBucket: "billeterie-app-c5800.appspot.com",
  );

  // Configuration Android
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyDemo-android-api-key-replace-this",
    appId: "1:000000000000:android:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "billeterie-app-c5800",
    storageBucket: "billeterie-app-c5800.appspot.com",
  );

  // Configuration iOS
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyDemo-ios-api-key-replace-this",
    appId: "1:000000000000:ios:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "billeterie-app-c5800",
    storageBucket: "billeterie-app-c5800.appspot.com",
    iosBundleId: "com.example.billeterieApp",
  );

  // Configuration macOS
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: "AIzaSyDemo-macos-api-key-replace-this",
    appId: "1:000000000000:macos:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "billeterie-app-c5800",
    storageBucket: "billeterie-app-c5800.appspot.com",
    iosBundleId: "com.example.billeterieApp",
  );
}
