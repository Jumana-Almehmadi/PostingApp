import 'firebase_options.dart';
import 'package:firebase/home_view.dart';
import 'package:firebase/login.dart';
import 'package:firebase/sharedprfs.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SharedPrefsHelper().init();

  // calling firebase

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // starting firebase

  runApp(const MyApp());
}

// ---------------- App Entry

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SharedPrefsHelper().getString('userEmail') == null
          ? LoginView() // if eqs null means user not found
          : HomeView(), // if not eqs null
    );
  }
}
