import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'screens/landing_page.dart';
import 'screens/login_page.dart';
import 'screens/home_page.dart';
import 'screens/glucose_page.dart';
import 'screens/insulin_page.dart';
import 'screens/carbs_page.dart';
import 'screens/profile_page.dart';
import 'screens/device_connection_page.dart';
import 'screens/clinical_setup_page.dart';
import 'services/auth_service.dart';
import 'services/data_service.dart';
import 'services/clinical_parameters_service.dart';
import 'services/algorithm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Configure Firebase Database for the correct region
  FirebaseDatabase.instance.databaseURL = 'https://insulin-manager-13826-default-rtdb.asia-southeast1.firebasedatabase.app';
  
  runApp(const InsulinApp());
}

class InsulinApp extends StatelessWidget {
  const InsulinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => DataService()),
        ChangeNotifierProvider(create: (_) => ClinicalParametersService()),
        ChangeNotifierProvider(create: (_) => AlgorithmService()),
      ],
      child: MaterialApp.router(
        title: 'Insulin Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4FC3F7),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF8FDFF),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Color(0xFF1565C0),
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Color(0xFF212121)),
            bodyMedium: TextStyle(color: Color(0xFF424242)),
            titleLarge: TextStyle(color: Color(0xFF212121)),
            titleMedium: TextStyle(color: Color(0xFF212121)),
            titleSmall: TextStyle(color: Color(0xFF424242)),
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/glucose',
      builder: (context, state) => const GlucosePage(),
    ),
    GoRoute(
      path: '/insulin',
      builder: (context, state) => const InsulinPage(),
    ),
    GoRoute(
      path: '/carbs',
      builder: (context, state) => const CarbsPage(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: '/devices',
      builder: (context, state) => const DeviceConnectionPage(),
    ),
    GoRoute(
      path: '/clinical-setup',
      builder: (context, state) {
        final isFirstTime = state.uri.queryParameters['firstTime'] == 'true';
        return ClinicalSetupPage(isFirstTime: isFirstTime);
      },
    ),
  ],
);
