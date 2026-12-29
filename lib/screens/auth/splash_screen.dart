import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:widget_flutter/providers/auth_provider.dart';
import 'package:widget_flutter/routes/app_route.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      final authProvider = context.read<AuthProvider>();
      await authProvider.initPrefs();
      if (!mounted) return;
      final token = authProvider.token;
      if (token != null && token.isNotEmpty) {
        debugPrint('Navigating to main-nav');
        final role = authProvider.user?.role;
        if (role == 'merchant') {
          context.go(AppRoute.merchantNav);
        } else {
          context.go(AppRoute.mianNav);
        }
      } else {
        debugPrint('No saved session; opening the app in browse mode');
        context.go(AppRoute.mianNav);
      }
    } catch (e) {
      debugPrint('Splash screen error: $e');
      if (!mounted) return;
      context.go(AppRoute.mianNav);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          "assets/logo/my_logo.png",
          width: 200,
        ),
        
      ),
    );
  }
}