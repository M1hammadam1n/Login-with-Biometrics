import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'package:test_auth/services/biometric_service.dart';
import 'package:test_auth/services/storage_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.storageService,
    required this.biometricService,
    required this.onAuthenticated,
  });

  final StorageService storageService;
  final BiometricService biometricService;
  final VoidCallback onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isAuthenticating = false;
  String? _errorMessage;
  List<BiometricType> _availableBiometrics = const <BiometricType>[];

  Future<void> _loginWithBiometrics() async {
    setState(() {
      _isAuthenticating = true;
      _errorMessage = null;
    });

    try {
      final isSupported = await widget.biometricService.isDeviceSupported();
      if (!isSupported) {
        _setError(
          'This device does not support biometric authentication through local_auth.',
        );
        return;
      }

      final biometrics = await widget.biometricService.getAvailableBiometrics();
      if (biometrics.isEmpty) {
        _setError('No fingerprint or Face ID credentials are enrolled.');
        return;
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _availableBiometrics = biometrics;
      });

      final isAuthenticated = await widget.biometricService.authenticate();
      if (!isAuthenticated) {
        _setError('Authentication was canceled or did not match.');
        return;
      }

      await widget.storageService.saveToken('secure_biometric_session_token');

      if (!mounted) {
        return;
      }

      widget.onAuthenticated();
    } on BiometricAuthException catch (error) {
      _setError(error.message);
    } catch (_) {
      _setError('An unexpected error occurred. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }
  }

  void _setError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth < 640 ? 24.0 : 40.0;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Card(
                    elevation: 0,
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.fingerprint_rounded,
                            size: 56,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Biometric Login',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Authenticate with your fingerprint or Face ID to continue.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: _isAuthenticating
                                ? null
                                : _loginWithBiometrics,
                            icon: _isAuthenticating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.lock_open_rounded),
                            label: Text(
                              _isAuthenticating
                                  ? 'Authenticating...'
                                  : 'Login with Biometrics',
                            ),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                          if (_availableBiometrics.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Text(
                              'Detected biometrics',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _availableBiometrics
                                  .map(
                                    (type) => Chip(
                                      avatar: Icon(
                                        _iconForBiometric(type),
                                        size: 18,
                                      ),
                                      label: Text(_labelForBiometric(type)),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: _errorMessage == null
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.errorContainer,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.error_outline_rounded,
                                              color: theme
                                                  .colorScheme
                                                  .onErrorContainer,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                _errorMessage!,
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onErrorContainer,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _labelForBiometric(BiometricType type) {
    return switch (type) {
      BiometricType.face => 'Face ID',
      BiometricType.fingerprint => 'Fingerprint',
      BiometricType.iris => 'Iris',
      BiometricType.strong => 'Strong Biometric',
      BiometricType.weak => 'Weak Biometric',
    };
  }

  IconData _iconForBiometric(BiometricType type) {
    return switch (type) {
      BiometricType.face => Icons.face_rounded,
      BiometricType.fingerprint => Icons.fingerprint_rounded,
      BiometricType.iris => Icons.visibility_rounded,
      BiometricType.strong || BiometricType.weak => Icons.verified_user_rounded,
    };
  }
}
