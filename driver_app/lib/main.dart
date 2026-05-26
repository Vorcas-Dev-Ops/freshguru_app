import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/splash_screen.dart';
import 'features/auth/register_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: FreshGuruDriverApp(),
    ),
  );
}

class FreshGuruDriverApp extends StatelessWidget {
  const FreshGuruDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fresh Guru - Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(
              nextScreen: RegisterScreen(),
            ),
        '/home': (context) => const HomeScreenPlaceholder(title: 'Driver Home'),
      },
    );
  }
}

class HomeScreenPlaceholder extends StatelessWidget {
  final String title;
  const HomeScreenPlaceholder({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Text(
          'Fresh Guru Driver App Ready\nSplash screen finished, home screen placeholder.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
