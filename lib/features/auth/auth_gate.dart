import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';
import '../shell/home_shell.dart';
import 'login_screen.dart';
import '../onboarding/onboarding_screen.dart';

/// Menentukan layar awal: Splash -> (Onboarding) -> Login / Beranda.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const _kOnboardingSeen = 'onboarding_seen';
  bool _onboardingSeen = true;

  @override
  void initState() {
    super.initState();
    _onboardingSeen =
        context.read<SharedPreferences>().getBool(_kOnboardingSeen) ?? false;
  }

  Future<void> _finishOnboarding() async {
    await context.read<SharedPreferences>().setBool(_kOnboardingSeen, true);
    setState(() => _onboardingSeen = true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isInitializing) return const SplashScreen();
    if (auth.isLoggedIn) return const HomeShell();
    if (!_onboardingSeen) {
      return OnboardingScreen(onFinished: _finishOnboarding);
    }
    return const LoginScreen();
  }
}

/// Splash: logo selama status login diperiksa.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco, size: 96, color: scheme.onPrimary),
            const SizedBox(height: 16),
            Text(
              'JejakKarbon',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Pantau jejak karbon harianmu',
              style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85)),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(color: scheme.onPrimary),
          ],
        ),
      ),
    );
  }
}
