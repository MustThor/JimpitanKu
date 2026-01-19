import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'screens/home_screen.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';
import 'services/theme_service.dart';
import 'utils/constants.dart';
import 'firebase_options.dart';
import 'models/income_entry.dart';
import 'models/daily_summary.dart';
import 'models/monthly_summary.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('[DEBUG] Starting app initialization...');

  // Initialize Firebase
  try {
    print('[DEBUG] Initializing Firebase...');
    print(
        '[DEBUG] Firebase options: ${DefaultFirebaseOptions.currentPlatform}');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('[DEBUG] Firebase initialized successfully');
    print('[DEBUG] Firebase app name: ${Firebase.app().name}');
    print(
        '[DEBUG] Firebase app is initialized: ${Firebase.app().options.apiKey != null}');
  } catch (e, stackTrace) {
    print('[ERROR] Firebase initialization failed: $e');
    print('[ERROR] Stack trace: $stackTrace');
    // Continue without Firebase for now
  }

  // Initialize Hive
  try {
    print('[DEBUG] Initializing Hive...');
    await Hive.initFlutter();

    // Register Hive adapters
    print('[DEBUG] Registering Hive adapters...');
    Hive.registerAdapter(IncomeEntryAdapter());
    Hive.registerAdapter(DailySummaryAdapter());
    Hive.registerAdapter(MonthlySummaryAdapter());
    print('[DEBUG] Hive adapters registered successfully');

    await HiveService().init();
    print('[DEBUG] Hive initialized successfully');
  } catch (e, stackTrace) {
    print('[ERROR] Hive initialization failed: $e');
    print('[ERROR] Stack trace: $stackTrace');
  }

  // Initialize SharedPreferences
  try {
    print('[DEBUG] Initializing SharedPreferences...');
    await SharedPreferences.getInstance();
    print('[DEBUG] SharedPreferences initialized successfully');
  } catch (e, stackTrace) {
    print('[ERROR] SharedPreferences initialization failed: $e');
    print('[ERROR] Stack trace: $stackTrace');
  }

  // Initialize Connectivity
  try {
    print('[DEBUG] Initializing Connectivity...');
    Connectivity connectivity = Connectivity();
    print('[DEBUG] Connectivity initialized successfully');
  } catch (e, stackTrace) {
    print('[ERROR] Connectivity initialization failed: $e');
    print('[ERROR] Stack trace: $stackTrace');
  }

  print('[DEBUG] All initialization complete, starting app...');
  runApp(const JimpitanKuApp());
}

class JimpitanKuApp extends StatefulWidget {
  const JimpitanKuApp({super.key});

  @override
  State<JimpitanKuApp> createState() => _JimpitanKuAppState();
}

class _JimpitanKuAppState extends State<JimpitanKuApp> {
  ThemeMode _themeMode = ThemeMode.system;
  final ThemeService _themeService = ThemeService();

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final savedTheme = await _themeService.getThemeMode();
    print('[DEBUG] Loaded theme mode from storage: $savedTheme');

    if (savedTheme != null) {
      setState(() {
        if (savedTheme == 'light') {
          _themeMode = ThemeMode.light;
        } else if (savedTheme == 'dark') {
          _themeMode = ThemeMode.dark;
        } else {
          _themeMode = ThemeMode.system;
        }
      });
      print('[DEBUG] Set theme mode to: $_themeMode');
    } else {
      print('[DEBUG] No saved theme found, using system default');
    }
  }

  void setThemeMode(ThemeMode mode) {
    print('[DEBUG] Setting theme mode to: $mode');
    setState(() {
      _themeMode = mode;
    });

    // Save to storage
    final modeString = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    _themeService.setThemeMode(modeString);
    print('[DEBUG] Saved theme mode to storage: $modeString');
  }

  @override
  Widget build(BuildContext context) {
    print('[DEBUG] Building MaterialApp with themeMode: $_themeMode');
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      home: HomeScreen(
        onThemeChanged: setThemeMode,
        currentThemeMode: _themeMode,
      ),
    );
  }
}
