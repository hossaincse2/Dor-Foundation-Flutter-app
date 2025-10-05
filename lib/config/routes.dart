import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/donors/donors_list_screen.dart';
import '../screens/donors/money_donation_screen.dart';
import '../screens/donors/record_donation_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String donorsList = '/donors-list';
  static const String recordDonation = '/record-donation';
  static const String moneyDonation = '/money-donation';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    home: (context) => const HomeScreen(),
    donorsList: (context) => const DonorsListScreen(),
    recordDonation: (context) => const RecordDonationScreen(),
    moneyDonation: (context) => const MoneyDonationScreen(),
    profile: (context) => const ProfileScreen(),
  };
}
