import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Replace these placeholder values by running:
/// flutterfire configure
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
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDfmPPIKS32Etp-RoA-P07xFPSVI47lItA',
    appId: '1:654494620427:web:f668ac57fc279c454e200e',
    messagingSenderId: '654494620427',
    projectId: 'anipedia-121904',
    authDomain: 'anipedia-121904.firebaseapp.com',
    databaseURL: 'https://anipedia-121904-default-rtdb.firebaseio.com',
    storageBucket: 'anipedia-121904.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyABfnzoPTAdd77JoT5wefwQ6Y0xNPFTh6Y',
    appId: '1:654494620427:android:7afb7f3e459184164e200e',
    messagingSenderId: '654494620427',
    projectId: 'anipedia-121904',
    databaseURL: 'https://anipedia-121904-default-rtdb.firebaseio.com',
    storageBucket: 'anipedia-121904.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCt4TnUVvx60ZB-VMqw_4FEzHE9KhQyEHw',
    appId: '1:654494620427:ios:5bfd6b7c78af5fa04e200e',
    messagingSenderId: '654494620427',
    projectId: 'anipedia-121904',
    databaseURL: 'https://anipedia-121904-default-rtdb.firebaseio.com',
    storageBucket: 'anipedia-121904.firebasestorage.app',
    iosBundleId: 'com.example.anipedia',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCt4TnUVvx60ZB-VMqw_4FEzHE9KhQyEHw',
    appId: '1:654494620427:ios:5bfd6b7c78af5fa04e200e',
    messagingSenderId: '654494620427',
    projectId: 'anipedia-121904',
    databaseURL: 'https://anipedia-121904-default-rtdb.firebaseio.com',
    storageBucket: 'anipedia-121904.firebasestorage.app',
    iosBundleId: 'com.example.anipedia',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDfmPPIKS32Etp-RoA-P07xFPSVI47lItA',
    appId: '1:654494620427:web:02621cc8ccb0a52e4e200e',
    messagingSenderId: '654494620427',
    projectId: 'anipedia-121904',
    authDomain: 'anipedia-121904.firebaseapp.com',
    databaseURL: 'https://anipedia-121904-default-rtdb.firebaseio.com',
    storageBucket: 'anipedia-121904.firebasestorage.app',
  );

}