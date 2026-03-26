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
        throw UnsupportedError('Not configured for Linux.');
      default:
        throw UnsupportedError('This platform is not supported.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBRCUqScCtswj2egZ6xHGqVKEEdkR9rfwo',
    appId: '1:867112799980:web:b229a9852db0df48189fc9',
    messagingSenderId: '867112799980',
    projectId: 'vybtunes',
    authDomain: 'vybtunes.firebaseapp.com',
    storageBucket: 'vybtunes.firebasestorage.app',
    measurementId: 'G-KHP68SNGH8',
  );



  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCETk5cxgA-86y2Gm1SeZgjwYMUv6DJFV4',
    appId: '1:867112799980:ios:198199fd63763d0a189fc9',
    messagingSenderId: '867112799980',
    projectId: 'vybtunes',
    storageBucket: 'vybtunes.firebasestorage.app',
    iosBundleId: 'com.example.vybtunesProject',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCETk5cxgA-86y2Gm1SeZgjwYMUv6DJFV4',
    appId: '1:867112799980:ios:198199fd63763d0a189fc9',
    messagingSenderId: '867112799980',
    projectId: 'vybtunes',
    storageBucket: 'vybtunes.firebasestorage.app',
    iosBundleId: 'com.example.vybtunesProject',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBAS9hP57tta3yTgvdHSzJMgWmOGSd3DyQ',
    appId: '1:867112799980:android:983bef24861dd9c2189fc9',
    messagingSenderId: '867112799980',
    projectId: 'vybtunes',
    storageBucket: 'vybtunes.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBRCUqScCtswj2egZ6xHGqVKEEdkR9rfwo',
    appId: '1:867112799980:web:f151081325bff193189fc9',
    messagingSenderId: '867112799980',
    projectId: 'vybtunes',
    authDomain: 'vybtunes.firebaseapp.com',
    storageBucket: 'vybtunes.firebasestorage.app',
    measurementId: 'G-6BCHDTDH4V',
  );

}