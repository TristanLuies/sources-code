import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_new_app_fixed/auth_gate.dart';
import 'package:my_new_app_fixed/auth_service.dart';
import 'package:my_new_app_fixed/diary_service.dart';
import 'package:my_new_app_fixed/forgot_pass.dart';
import 'package:my_new_app_fixed/home_page.dart';
import 'package:my_new_app_fixed/login_page.dart';
import 'package:my_new_app_fixed/presence_service.dart';
import 'package:my_new_app_fixed/signup_page.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize presence service
  final presenceService = PresenceService();
  presenceService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthService()),
        ChangeNotifierProvider(create: (context) => DiaryService()),
        Provider.value(value: presenceService),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Personal App',
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
      routes: {
        LoginPage.id: (context) => const LoginPage(),
        SignupPage.id: (context) => const SignupPage(),
        HomePage.id: (context) => const HomePage(),
        ForgotPassPage.id: (context) => const ForgotPassPage(),
      },
    );
  }
}
