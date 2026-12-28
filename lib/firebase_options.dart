import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static bool get isConfigured =>
      web.apiKey.isNotEmpty && web.projectId.isNotEmpty;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDbIU-bHFP6rgi7_cqOl9qntOI3KGeMqRk',
    appId: '1:849804153816:web:e7b2f81a2d33577f6018ad',
    messagingSenderId: '849804153816',
    projectId: 'pg-management-861b0',
    authDomain: 'pg-management-861b0.firebaseapp.com',
    storageBucket: 'pg-management-861b0.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCYogkSZe_CU3tOAgpxc_Lik4c3skQR6xs',
    appId: '1:849804153816:android:43815e8772bfeeb76018ad',
    messagingSenderId: '849804153816',
    projectId: 'pg-management-861b0',
    storageBucket: 'pg-management-861b0.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC1XIKUom-u-ps-kf45BznCZ4mTPAGS97s',
    appId: '1:849804153816:ios:85d2242ffdba2fa06018ad',
    messagingSenderId: '849804153816',
    projectId: 'pg-management-861b0',
    storageBucket: 'pg-management-861b0.firebasestorage.app',
    iosBundleId: 'com.example.pgManagementSaas',
  );
}
