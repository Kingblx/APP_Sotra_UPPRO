import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'router.dart';

void main() {
  runApp(const SotraYamConnectApp());
}

class SotraYamConnectApp extends StatelessWidget {
  const SotraYamConnectApp({super.key});

  static const Color sotraGreen = Color(0xFF009E60);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'SOTRA YAM-Connect',
      theme: ThemeData(
        primaryColor: sotraGreen,
        colorScheme: ColorScheme.fromSeed(seedColor: sotraGreen),
        useMaterial3: true,
        fontFamily: GoogleFonts.poppins().fontFamily,
      ),
      routerConfig: AppRouter.router,
    );
  }
}
