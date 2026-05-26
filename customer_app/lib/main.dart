import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/splash_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/personal_details_screen.dart';
import 'features/auth/business_details_screen.dart';
import 'features/auth/approval_pending_screen.dart';

import 'features/home/home_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: FreshGuruCustomerApp(),
    ),
  );
}

class FreshGuruCustomerApp extends StatelessWidget {
  const FreshGuruCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fresh Guru - Customer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        if (settings.name == '/personal_details') {
          final mobileNumber = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => PersonalDetailsScreen(mobileNumber: mobileNumber),
          );
        }
        return null;
      },
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/business_details': (context) => const BusinessDetailsScreen(),
        '/approval_pending': (context) => const ApprovalPendingScreen(),
      },
    );
  }
}

