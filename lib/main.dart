import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:barber_shop/pages/splash_page.dart';
import 'package:barber_shop/pages/user/welcome_page.dart';
import 'package:barber_shop/pages/auth/login_page.dart';
import 'package:barber_shop/pages/auth/register_page.dart';
import 'package:barber_shop/pages/auth/register_success_page.dart';
import 'package:barber_shop/pages/user/home_page.dart';
import 'package:barber_shop/pages/user/history_page.dart';
import 'package:barber_shop/pages/user/profile_page.dart';
import 'package:barber_shop/pages/user/settings_page.dart';
import 'package:barber_shop/pages/admin/admin_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gwygqtwbdptftptrdcak.supabase.co',
    publishableKey: 'sb_publishable_KBT2xmkBce4En3ydfM5Zhg_x8EeMWsb',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // START APP DARI SPLASH (loading animasi), lalu otomatis ke WELCOME
      initialRoute: "/splash",

      routes: {
        // SPLASH / LOADING SCREEN
        // Route "/" tetap WelcomePage, jadi tombol/logout yang kembali ke "/"
        // tidak memutar splash lagi.
        "/splash": (context) => SplashPage(next: (_) => const WelcomePage()),

        // WELCOME
        "/": (context) => const WelcomePage(),

        // LOGIN
        "/login": (context) => const LoginPage(),

        // REGISTER
        "/register": (context) => const RegisterPage(),

        // REGISTER SUCCESS
        "/register-success": (context) => const RegisterSuccessPage(),

        // HOME
        "/home": (context) => const HomePage(),

        // BOOKING

        // HISTORY
        "/history": (context) => const HistoryPage(),

        // PROFIL
        "/profile": (context) => const ProfilePage(),

        // SETTINGS
        "/settings": (context) => const SettingsPage(),

        // HOME ADMIN
        "/admin-home": (context) => const AdminHomePage(),
      },

      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xff0D0D0D),
        useMaterial3: true,
      ),
    );
  }
}
