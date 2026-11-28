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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyCfTnX2wUXJQesbg7giOLhBKgPaUa-Xa8k',
    appId: '1:998759813161:web:fa9781826e2635e0b58c38',
    messagingSenderId: '998759813161',
    projectId: 'chronon-a996e',
    authDomain: 'chronon-a996e.firebaseapp.com',
    storageBucket: 'chronon-a996e.firebasestorage.app',
    measurementId: 'G-FXBWR0QCHQ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCbNwc17rmdwmvZ0QKFTpHugb2quRXVIS8',
    appId: '1:998759813161:android:ad2c64b74d04ac3db58c38',
    messagingSenderId: '998759813161',
    projectId: 'chronon-a996e',
    storageBucket: 'chronon-a996e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBASmj-dBvrAR_VOcPqdj_0_gEoTboqcFA',
    appId: '1:998759813161:ios:5406c47f05b376f9b58c38',
    messagingSenderId: '998759813161',
    projectId: 'chronon-a996e',
    storageBucket: 'chronon-a996e.firebasestorage.app',
    iosBundleId: 'com.example.uniSchedule',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCfTnX2wUXJQesbg7giOLhBKgPaUa-Xa8k',
    appId: '1:998759813161:web:b28d17e2f6d8cd25b58c38',
    messagingSenderId: '998759813161',
    projectId: 'chronon-a996e',
    authDomain: 'chronon-a996e.firebaseapp.com',
    storageBucket: 'chronon-a996e.firebasestorage.app',
    measurementId: 'G-KCW5V3P38C',
  );
}
