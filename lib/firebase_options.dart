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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBorfvKSMhLr06EsrThWWlUuyZsIg5AUDg',
    appId: '1:684464855386:web:d1e7da4c87d6114c73fb63',
    messagingSenderId: '684464855386',
    projectId: 'firebday1project',
    authDomain: 'firebday1project.firebaseapp.com',
    storageBucket: 'firebday1project.firebasestorage.app',
    measurementId: 'G-3FRDVPG35H',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCRXSen3JKftjRWGiaGAe6XgoN70M46q10',
    appId: '1:846486841107:android:09c78f6abeb3ae973cdce6',
    messagingSenderId: '846486841107',
    projectId: 'fir-project-68b8b',
    storageBucket: 'fir-project-68b8b.firebasestorage.app',
  );
}
