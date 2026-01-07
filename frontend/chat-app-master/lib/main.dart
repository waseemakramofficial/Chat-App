import 'package:chat_app/Screens/Authentication/login_screen.dart';
import 'package:chat_app/Screens/Main%20Screens/Home_Screen.dart';
import 'package:chat_app/Screens/Main%20Screens/Main_Screen.dart';
import 'package:chat_app/Services/ApiService.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences prefs;

 main() async {

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
     debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}


