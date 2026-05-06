import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/food_provider.dart';
import 'screens/home_dashboard_screen.dart';
import 'screens/sign_in_screen.dart';
import 'utils/role_navigation.dart';
import 'features/navigation/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // Make status bar and nav bar transparent so our UI owns the full screen.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Enable true edge-to-edge on Android
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const ZeroBiteApp());
}

/// Root widget of the ZeroBite application.
class ZeroBiteApp extends StatelessWidget {
  const ZeroBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..initialize(),
        ),
        ChangeNotifierProvider(
          create: (_) => FoodProvider()..initializeSampleData(),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            // Force rebuild when auth state changes.
            key: ValueKey(auth.isAuthenticated),
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: _buildHome(auth),
            routes: {
              '/dashboard': (_) => const MainNavigationScreen(homeTab: HomeDashboardScreen()),
              '/signin': (_) => const SignInScreen(),
            },
          );
        },
      ),
    );
  }

  Widget _buildHome(AuthProvider auth) {
    if (!auth.isInitialized) return const _LoadingScreen();
    if (auth.isAuthenticated) {
      return _RoleBasedHomeScreen(
        role: auth.currentUser?.role,
        userId: auth.currentUser?.id ?? '',
      );
    }
    return const SignInScreen();
  }
}

// ─── Loading Screen ───────────────────────────────────────────────────────────

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E7D32),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.eco_outlined,
                size: 64,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'ZeroBite',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Role-Based Router ────────────────────────────────────────────────────────

class _RoleBasedHomeScreen extends StatefulWidget {
  final String? role;
  final String userId;

  const _RoleBasedHomeScreen({required this.role, required this.userId});

  @override
  State<_RoleBasedHomeScreen> createState() => _RoleBasedHomeScreenState();
}

class _RoleBasedHomeScreenState extends State<_RoleBasedHomeScreen> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    if (_isNavigating) return;
    _isNavigating = true;

    // Wait one frame so the widget tree is fully built before navigating.
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    await RoleNavigation.navigateBasedOnRole(context, widget.role, widget.userId);
  }

  @override
  Widget build(BuildContext context) => const _LoadingScreen();
}
