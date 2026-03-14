import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricAuthException implements Exception {
  const BiometricAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BiometricService {
  BiometricService({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  bool get _supportsLocalAuth {
    if (kIsWeb) {
      return false;
    }

    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      TargetPlatform.fuchsia || TargetPlatform.linux => false,
    };
  }

  Future<bool> isDeviceSupported() async {
    if (!_supportsLocalAuth) {
      return false;
    }

    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return canCheckBiometrics || isDeviceSupported;
    } on PlatformException {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    if (!_supportsLocalAuth) {
      return const <BiometricType>[];
    }

    try {
      return _localAuth.getAvailableBiometrics();
    } on PlatformException {
      return const <BiometricType>[];
    }
  }

  Future<bool> authenticate() async {
    if (!_supportsLocalAuth) {
      throw const BiometricAuthException(
        'Biometric authentication is not available on this platform.',
      );
    }

    try {
      return await _localAuth.authenticate(
        localizedReason: 'Use your biometric credential to log in',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on PlatformException catch (error) {
      throw BiometricAuthException(_messageForErrorCode(error.code));
    } on MissingPluginException {
      throw const BiometricAuthException(
        'Biometric authentication is not available on this device.',
      );
    } catch (_) {
      throw const BiometricAuthException(
        'Unable to complete biometric authentication right now.',
      );
    }
  }

  String _messageForErrorCode(String code) {
    switch (code) {
      case 'NotAvailable':
      case 'notAvailable':
        return 'Biometric authentication is not available on this device.';
      case 'NotEnrolled':
      case 'notEnrolled':
        return 'Enroll Face ID or fingerprint on the device first.';
      case 'LockedOut':
      case 'lockedOut':
        return 'Biometric authentication is temporarily locked. Try again later.';
      case 'PermanentlyLockedOut':
      case 'permanentlyLockedOut':
        return 'Biometric authentication is locked due to too many attempts.';
      case 'PasscodeNotSet':
      case 'passcodeNotSet':
        return 'Set a device passcode before using biometric authentication.';
      default:
        return 'Biometric authentication failed. Please try again.';
    }
  }
}
