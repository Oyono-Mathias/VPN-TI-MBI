// Flutter 3.50 signale cette bibliothèque comme ancienne ; elle reste nécessaire
// pour cette première version tant que l'interface n'est pas migrée.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(const VpnTiMbiApp());
}

class VpnTiMbiApp extends StatelessWidget {
  const VpnTiMbiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF071426);
    const cardBlue = Color(0xFF102642);
    const accentBlue = Color(0xFF536DFE);

    return MaterialApp(
      title: 'VPN TI MBI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentBlue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(
        cardBlue: cardBlue,
        accentBlue: accentBlue,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.cardBlue,
    required this.accentBlue,
    super.key,
  });

  final Color cardBlue;
  final Color accentBlue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: cardBlue,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.shield_rounded,
                      size: 42,
                      color: accentBlue,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'VPN TI MBI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bienvenue dans votre application VPN',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFB8C5D6),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardBlue,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF203B5D),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: Color(0xFF4ADE80),
                          size: 30,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Application installée',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Cette première version sert uniquement à tester '
                          'l’écran d’accueil.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFB8C5D6),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Version de test 0.1.0',
                    style: TextStyle(
                      color: Color(0xFF8293A8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
