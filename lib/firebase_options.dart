
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;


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
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDEyv7bLMT_zOcgQSWJS_qlGu89rPtTSq0',
    appId: '1:862294632077:web:a119cd8e0cd5b454dea4c4',
    messagingSenderId: '862294632077',
    projectId: 'createhub-12dcc',
    authDomain: 'createhub-12dcc.firebaseapp.com',
    storageBucket: 'createhub-12dcc.firebasestorage.app',
    measurementId: 'G-RFMJN1BENS',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDueTFEQQRsjMqRrImJktL9gTJazbsZSFM',
    appId: '1:862294632077:android:3ade5d97fbd00bf2dea4c4',
    messagingSenderId: '862294632077',
    projectId: 'createhub-12dcc',
    storageBucket: 'createhub-12dcc.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBNoUIMiQe7VnqfoQKf2mdIfmkAK97pDr4',
    appId: '1:862294632077:ios:c381ca077cffe73fdea4c4',
    messagingSenderId: '862294632077',
    projectId: 'createhub-12dcc',
    storageBucket: 'createhub-12dcc.firebasestorage.app',
    iosBundleId: 'com.example.createhub',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBNoUIMiQe7VnqfoQKf2mdIfmkAK97pDr4',
    appId: '1:862294632077:ios:c381ca077cffe73fdea4c4',
    messagingSenderId: '862294632077',
    projectId: 'createhub-12dcc',
    storageBucket: 'createhub-12dcc.firebasestorage.app',
    iosBundleId: 'com.example.createhub',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDEyv7bLMT_zOcgQSWJS_qlGu89rPtTSq0',
    appId: '1:862294632077:web:aed62ed58d1ad08cdea4c4',
    messagingSenderId: '862294632077',
    projectId: 'createhub-12dcc',
    authDomain: 'createhub-12dcc.firebaseapp.com',
    storageBucket: 'createhub-12dcc.firebasestorage.app',
    measurementId: 'G-YK0PQBL53W',
  );
}
