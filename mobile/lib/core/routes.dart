import 'package:flutter/material.dart';

import '../features/auth/auth_gate.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/badges/badges_screen.dart';
import '../features/games/games_screen.dart';
import '../features/history/history_screen.dart';
import '../features/home/home_screen.dart';
import '../features/leaderboard/leaderboard_screen.dart';
import '../features/plant_game/plant_game_screen.dart';
import '../features/play/camera_screen.dart';
import '../features/play/object_game_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/stats/stats_screen.dart';

/// Toutes les routes de l'application.
class AppRoutes {
  static const String root = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String profile = '/profile';
  static const String home = '/home';
  static const String games = '/games';
  static const String plantGame = '/plant-game';
  static const String stats = '/stats';
  static const String objectGame = '/object-game';
  static const String camera = '/camera';
  static const String history = '/history';
  static const String leaderboard = '/leaderboard';
  static const String badges = '/badges';

  static final Map<String, WidgetBuilder> pages = {
    root: (_) => const AuthGate(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    profile: (_) => const ProfileScreen(),
    home: (_) => const HomeScreen(),
    games: (_) => const GamesScreen(),
    plantGame: (_) => const PlantGameScreen(),
    stats: (_) => const StatsScreen(),
    objectGame: (_) => const ObjectGameScreen(),
    camera: (_) => const CameraScreen(),
    history: (_) => const HistoryScreen(),
    leaderboard: (_) => const LeaderboardScreen(),
    badges: (_) => const BadgesScreen(),
  };
}
