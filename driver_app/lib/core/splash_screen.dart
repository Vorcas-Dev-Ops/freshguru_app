import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'vegetable_animation.dart';
import '../features/auth/register_screen.dart';
import '../features/home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startSplashTimer();
  }

  void _startSplashTimer() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    // Simulate some loading time
    await Future.delayed(const Duration(seconds: 3));
    _navigateToNext(token != null);
  }

  void _navigateToNext(bool isAuthenticated) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => isAuthenticated ? const HomeScreen() : const RegisterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFFAFAFA),
      body: Center(
        child: VegetableAnimation(showText: true),
      ),
    );
  }
}
