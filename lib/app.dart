import 'package:flutter/material.dart';
import 'package:flutter_pemula_project/view/home_page.dart';

class SubmissionApp extends StatelessWidget {
  const SubmissionApp({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF155BCB);
    const background = Color(0xFFF5F7FB);
    return MaterialApp(
      title: 'Kantor Google',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: blue).copyWith(
          primary: blue,
          surface: Colors.white,
          onSurface: const Color(0xFF172339),
          onSurfaceVariant: const Color(0xFF536176),
          outlineVariant: const Color(0xFFDBE2ED),
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
        ),
        fontFamily: 'Plus Jakarta Sans',
      ),
      home: const HomePage(),
    );
  }
}
