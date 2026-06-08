import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'services/fcm_service.dart';
import 'services/local_notification_service.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await FCMService.init();
  await LocalNotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'RefillScent',

      theme: ThemeData(
        primarySwatch: Colors.purple,
      ),

      home: StreamBuilder<User?>(

        stream:
            FirebaseAuth.instance
                .authStateChanges(),

        builder: (context, snapshot) {

          // LOADING
          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Scaffold(
              body: Center(
                child:
                    CircularProgressIndicator(),
              ),
            );
          }

          // LOGIN
          if (snapshot.hasData) {

            return const HomePage();
          }

          // LOGOUT
          return const LoginPage();
        },
      ),
    );
  }
}