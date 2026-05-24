import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import './screens/user/user_dashboard.dart';
import './screens/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCZXM2m7pl0J6iPyY0NILNIzGydzh4ORDs",
      authDomain: "printflow-34b5a.firebaseapp.com",
      projectId: "printflow-34b5a",
      storageBucket: "printflow-34b5a.firebasestorage.app",
      messagingSenderId: "535921262295",
      appId: "1:535921262295:web:579cfd4c9984739359fa92",
      measurementId: "G-KQZW9N1SS7",
    ),
  );

  runApp(const PrintFlowApp());
}

class PrintFlowApp extends StatelessWidget {
  const PrintFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PrintFlow',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system, // Segue o sistema (Dia/Noite)

      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF0047FF),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Montserrat',
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0047FF),
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: 'Montserrat',
        useMaterial3: true,
      ),

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }

          if (snapshot.hasData) {
            // Se o erro persistir aqui, precisamos ajustar o arquivo user_dashboard.dart
            return const UserDashboard();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
