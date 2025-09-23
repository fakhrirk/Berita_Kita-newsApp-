import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/screens/api_screen.dart';
import 'package:news_app/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Berita Kita',
      theme: ThemeData(useMaterial3: true),
      // SplashScreen jadi halaman awal
      home: const SplashScreen(),
      // Definisikan rute
      getPages: [
        GetPage(name: '/home', page: () => ApiScreen()),
        GetPage(name: '/api', page: () => ApiScreen()),
      ],
    );
  }
}
