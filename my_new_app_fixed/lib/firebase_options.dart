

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
    apiKey: 'AIzaSyATD0B8lIJkS_Cku-xcqEuFS9S8vJKg3wo',
    appId: '1:303533277415:web:caa7c80366ab275a4ee242',
    messagingSenderId: '303533277415',
    projectId: 'my-app-b6db5',
    authDomain: 'my-app-b6db5.firebaseapp.com',
    databaseURL: 'https://my-app-b6db5-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'my-app-b6db5.appspot.com',
    measurementId: 'G-M1S09CHFV2',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC4dZASwziIWylupRfmgQ8Pp3YS2jpJkYA',
    appId: '1:303533277415:android:b5f11506b648f91a4ee242', // Replace with your Android App ID
    messagingSenderId: '303533277415',
    projectId: 'my-app-b6db5',
    databaseURL: 'https://my-app-b6db5-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'my-app-b6db5.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_API_KEY', // Replace with your iOS API key
    appId: 'YOUR_APP_ID', // Replace with your iOS App ID
    messagingSenderId: '303533277415',
    projectId: 'my-app-b6db5',
    databaseURL: 'https://my-app-b6db5-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'my-app-b6db5.appspot.com',
    iosBundleId: 'com.example.myApp', // Replace with your iOS Bundle ID
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_API_KEY', // Replace with your macOS API key
    appId: 'YOUR_APP_ID', // Replace with your macOS App ID
    messagingSenderId: '303533277415',
    projectId: 'my-app-b6db5',
    databaseURL: 'https://my-app-b6db5-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'my-app-b6db5.appspot.com',
    iosBundleId: 'com.example.myApp.runner', // Replace with your macOS Bundle ID
  );
}
