import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'features/auth/auth_gate.dart';
import 'providers/auth_provider.dart';
import 'data/repositories/activity_repository.dart';
import 'data/repositories/emission_factor_repository.dart';
import 'data/repositories/gamification_repository.dart';
import 'data/repositories/user_repository.dart';
import 'providers/activity_provider.dart';
import 'providers/emission_provider.dart';
import 'providers/gamification_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';

class JejakKarbonApp extends StatelessWidget {
  const JejakKarbonApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: prefs),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),

        // Anggota 2: autentikasi dan uid pengguna untuk semua modul.
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthRepository()),
        ),

        // Anggota 2: profil & target harian (users/{uid}).
        ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
          create: (_) => ProfileProvider(UserRepository()),
          update: (_, auth, profile) => profile!..bindUser(auth.uid),
        ),

        // Anggota 3: kalkulator emisi (faktor emisi dari Firestore + cadangan lokal).
        ChangeNotifierProxyProvider<AuthProvider, EmissionProvider>(
          create: (_) => EmissionProvider(EmissionFactorRepository()),
          update: (_, auth, emission) => emission!..bindUser(auth.uid),
        ),

        // Anggota 1: pencatatan aktivitas (users/{uid}/activities).
        ChangeNotifierProxyProvider<AuthProvider, ActivityProvider>(
          create: (_) => ActivityProvider(ActivityRepository()),
          update: (_, auth, activity) => activity!..bindUser(auth.uid),
        ),

        // Anggota 4: tantangan, poin, badge. Membaca perubahan data activities.
        ChangeNotifierProxyProvider3<AuthProvider, ProfileProvider,
            ActivityProvider, GamificationProvider>(
          create: (_) => GamificationProvider(GamificationRepository()),
          update: (_, auth, profile, activity, game) => game!
            ..bindDependencies(
              uid: auth.uid,
              profile: profile.profile,
              // null selama data aktivitas belum termuat, agar poin tidak
              // dihitung dari daftar kosong.
              activities: activity.isLoaded ? activity.allActivities : null,
            ),
        ),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JejakKarbon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: context.watch<SettingsProvider>().themeMode,
      home: const AuthGate(),
    );
  }
}
