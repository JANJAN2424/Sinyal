import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDAiFutxOGIqC5nt8pWbaWi2DZfepxbnQ4',
    appId: '1:88114908795:android:6f7ffada441826f1195cde',
    messagingSenderId: '88114908795',
    projectId: 'sinyal-f5ec2',
    storageBucket: 'sinyal-f5ec2.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDFOqaTduEvSyygr98zayE05lGMJsKxlJs',
    appId: '1:88114908795:web:395760612c6dd5bd195cde',
    messagingSenderId: '88114908795',
    projectId: 'sinyal-f5ec2',
    storageBucket: 'sinyal-f5ec2.firebasestorage.app',
    authDomain: 'sinyal-f5ec2.firebaseapp.com',
    measurementId: 'G-7HC54QHSH6',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDFOqaTduEvSyygr98zayE05lGMJsKxlJs',
    appId: '1:88114908795:web:395760612c6dd5bd195cde',
    messagingSenderId: '88114908795',
    projectId: 'sinyal-f5ec2',
    storageBucket: 'sinyal-f5ec2.firebasestorage.app',
    authDomain: 'sinyal-f5ec2.firebaseapp.com',
    measurementId: 'G-7HC54QHSH6',
  );
}
