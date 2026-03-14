import 'package:flutter/material.dart';

import 'package:test_auth/screens/home_screen.dart';
import 'package:test_auth/screens/login_screen.dart';
import 'package:test_auth/services/biometric_service.dart';
import 'package:test_auth/services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({
    super.key,
    StorageService? storageService,
    BiometricService? biometricService,
  }) : storageService = storageService ?? StorageService(),
       biometricService = biometricService ?? BiometricService();

  final StorageService storageService;
  final BiometricService biometricService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biometric Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      home: AuthFlow(
        storageService: storageService,
        biometricService: biometricService,
      ),
    );
  }
}

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthFlow extends StatefulWidget {
  const AuthFlow({
    super.key,
    required this.storageService,
    required this.biometricService,
  });

  final StorageService storageService;
  final BiometricService biometricService;

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  AuthStatus _authStatus = AuthStatus.checking;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  // Restores the persisted token so the app can reopen the authenticated view.
  Future<void> _restoreSession() async {
    final token = await widget.storageService.readToken();

    if (!mounted) {
      return;
    }

    setState(() {
      _authStatus = token != null && token.isNotEmpty
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    });
  }

  void _markAuthenticated() {
    setState(() {
      _authStatus = AuthStatus.authenticated;
    });
  }

  void _markLoggedOut() {
    setState(() {
      _authStatus = AuthStatus.unauthenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: switch (_authStatus) {
        AuthStatus.checking => const _LoadingScreen(),
        AuthStatus.authenticated => HomeScreen(
          key: const ValueKey('home-screen'),
          storageService: widget.storageService,
          onLoggedOut: _markLoggedOut,
        ),
        AuthStatus.unauthenticated => LoginScreen(
          key: const ValueKey('login-screen'),
          storageService: widget.storageService,
          biometricService: widget.biometricService,
          onAuthenticated: _markAuthenticated,
        ),
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
