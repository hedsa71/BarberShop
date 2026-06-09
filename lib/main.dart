import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/register_success_page.dart';
import 'pages/home_page.dart';
import 'pages/booking_page.dart';
import 'pages/history_page.dart';
import 'pages/profile_page.dart';
import 'pages/settings_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // START APP DARI WELCOME
      initialRoute: "/",

      routes: {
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
        "/booking": (context) => const BookingPage(),

        // HISTORY
        "/history": (context) => const HistoryPage(),

        // PROFIL
        "/profile": (context) => const ProfilePage(),
        
        // SETTINGS
        "/settings": (context) => const SettingsPage(),
      },

      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xff0D0D0D),
        useMaterial3: true,
      ),
    );
  }
}
