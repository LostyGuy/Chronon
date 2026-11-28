import 'package:flutter/material.dart';
import 'package:chronon/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

// ---- Setting The Browser Version ----
import 'package:chronon/v0/main.dart' as active_version;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  active_version.main();
}
