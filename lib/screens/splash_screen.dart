import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_colors.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'bride_home_screen.dart';
import 'provider_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
      return;
    }

    final role = await AuthService().getUserRole();

    if (!mounted) return;

    Widget destination;

    if (role == 'provider') {
      destination = const ProviderHomeScreen();
    } else if (role == 'bride') {
      destination = const BrideHomeScreen();
    } else {
      await AuthService().logout();
      destination = const LoginScreen();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blush,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.spa_outlined,
              size: 75,
              color: AppColors.gold,
            ),
            const SizedBox(height: 18),
            const Text(
              'Bridal Beauty Hub',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your Wedding Beauty, All in One Place',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 35),
            const CircularProgressIndicator(
              color: AppColors.gold,
            ),
          ],
        ),
      ),
    );
  }
}