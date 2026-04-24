import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yasam_rehberi/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Sadece dikey mod
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  runApp(const YasamRehberiApp());
}

class YasamRehberiApp extends StatelessWidget {
  const YasamRehberiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Erişilebilir Yaşam Rehberi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.black, // Yüksek kontrast
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
