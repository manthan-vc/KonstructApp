// Dart imports:
import 'dart:developer';

// Package imports:
import 'package:local_auth/local_auth.dart';

class AuthService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> authenticateWithBiometrics() async {
    bool isAuthenticated = false;
    try {
      final bool isSupported = await _localAuth.isDeviceSupported();
      final bool canCheck = await _localAuth.canCheckBiometrics;

      if (!isSupported || !canCheck) {
        return false;
      }

      isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access konstruct',
        options: const AuthenticationOptions(
          useErrorDialogs: true,
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      log(e.toString());
    }

    return isAuthenticated;
  }

  Future<bool> authenticateWithDeviceCredential() async {
    bool isAuthenticated = false;
    try {
      final bool isSupported = await _localAuth.isDeviceSupported();

      if (!isSupported) {
        return false;
      }

      // Check if any authentication method is available
      final bool canCheck = await _localAuth.canCheckBiometrics;
      final List<BiometricType> availableBiometrics =
          await _localAuth.getAvailableBiometrics();

      // If device has no biometrics and can't check biometrics,
      // it likely has no device credentials set up
      if (!canCheck && availableBiometrics.isEmpty) {
        log('No authentication methods available on device');
        return false;
      }

      isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Authenticate to continue',
        options: const AuthenticationOptions(
          useErrorDialogs: true,
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (e) {
      log(e.toString());
    }

    return isAuthenticated;
  }

  // Helper method to check if device has any auth configured
  Future<bool> hasAuthenticationConfigured() async {
    try {
      final bool isSupported = await _localAuth.isDeviceSupported();
      if (!isSupported) return false;

      final bool canCheck = await _localAuth.canCheckBiometrics;
      final List<BiometricType> availableBiometrics =
          await _localAuth.getAvailableBiometrics();

      return canCheck || availableBiometrics.isNotEmpty;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }
}
