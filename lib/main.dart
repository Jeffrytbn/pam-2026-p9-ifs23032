import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_notifier.dart';
import 'providers/auth_provider.dart';
import 'providers/quiz_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/quizzes/quiz_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (ctx, theme, _) {
          return MaterialApp(
            title:                    'AI Quiz Generator',
            debugShowCheckedModeBanner: false,
            theme:                    AppTheme.light,
            darkTheme:                AppTheme.dark,
            themeMode:                theme.themeMode,
            home:                     const _SplashRouter(),
          );
        },
      ),
    );
  }
}

/// Router awal: cek token di SharedPreferences
/// → jika ada → QuizScreen
/// → jika tidak → LoginScreen
class _SplashRouter extends StatefulWidget {
  const _SplashRouter();

  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthProvider>();
    final loggedIn = await auth.checkLoginStatus();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => loggedIn ? const QuizScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ── Splash screen sederhana saat cek auth ─────────────────────────
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            begin:  Alignment.topLeft,
            end:    Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.psychology_rounded,
                size:  72,
                color: Colors.white,
              ),
              SizedBox(height: 20),
              Text(
                'AI Quiz Generator',
                style: TextStyle(
                  color:      Colors.white,
                  fontSize:   26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Smart Learning Platform',
                style: TextStyle(
                  color:    Colors.white70,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 40),
              CircularProgressIndicator(
                color:       Colors.white,
                strokeWidth: 2.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
