// Dart imports:
import 'dart:async';
import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/biometric/local_biometric.dart';
import 'package:konstruct/src/bottomNav/screen/bottom_navigation_screen.dart';
import 'package:konstruct/src/login/screen/login_screen.dart';
import '../../../pushNotification/firebase_api.dart';
import '../../../widget/custom_text_t.dart';
import '../../profile/model/profile_model.dart';
import '../../security/securityBottomBar/screens/security_bottom_navigation_screen.dart';
import '../../staff/staffBottomBar/screens/staff_bottom_navigation_screen.dart';

class SplashController extends GetxController {
  final AuthService _authService = AuthService();

  @override
  void onInit() {
    super.onInit();
    _initSplash();
  }

  Future<void> _initSplash() async {
    final upgrader = Upgrader();
    // Run update check in parallel with minimum 1.5s splash display
    await Future.wait([
      Future.delayed(const Duration(milliseconds: 1500)),
      upgrader
          .initialize()
          .timeout(const Duration(seconds: 2), onTimeout: () => false),
    ]);
    await checkForAppUpdate(upgrader: upgrader);
    await _startBiometricFlow();
  }

  Future<void> checkForAppUpdate({Upgrader? upgrader}) async {
    final activeUpgrader = upgrader ?? Upgrader();
    if (upgrader == null) {
      await activeUpgrader.initialize();
    }

    if (activeUpgrader.shouldDisplayUpgrade()) {
      await Get.dialog(
        UpgradeAlert(
          upgrader: activeUpgrader,
          showIgnore: false,
          showLater: false,
          dialogStyle: Platform.isAndroid
              ? UpgradeDialogStyle.material
              : UpgradeDialogStyle.cupertino,
          onUpdate: launchAppOrPlayStore,
        ),
        barrierDismissible: false, // Block closing by tapping outside
      );
    }
  }

  bool launchAppOrPlayStore() {
    final appId =
        Platform.isAndroid ? 'com.vibecopilot.konstruct' : '6754638496';
    final url = Uri.parse(
      Platform.isAndroid
          ? "market://details?id=$appId"
          : "https://apps.apple.com/app/id$appId",
    );
    launchUrl(url, mode: LaunchMode.externalApplication);
    return true;
  }

  void checkLogin() async {
    final String refreshToken = await LocalPreference.getRefreshToken();
    final String accessToken = await LocalPreference.getAccessToken();
    if (refreshToken.isEmpty) {
      await LocalPreference.clearPreferences();
      Get.off(() => LoginScreen());
      return;
    }
    try {
      RemoteMessage? initialMessage;
      try {
        initialMessage = await FirebaseMessaging.instance.getInitialMessage();
        await FirebaseApi().initNotification(initialMessage);
      } catch (fcmErr) {
        log("FCM initNotification error in splash: $fcmErr");
      }
      Map<String, dynamic> decodeToken =
          Map<String, dynamic>.from(JwtDecoder.decode(accessToken));
      ProfileModel profile = ProfileModel.fromJson(decodeToken);
      final isExpired = JwtDecoder.isExpired(refreshToken);
      // Retrieve any pending notification data cached during cold start
      Map<String, dynamic>? pendingData = FirebaseApi.pendingNotificationData ??
          await LocalPreference.getPendingNotification();

      // Fallback to initialMessage if not captured yet
      if ((pendingData == null || pendingData.isEmpty) &&
          initialMessage != null) {
        final Map<String, dynamic> combined =
            Map<String, dynamic>.from(initialMessage.data);
        if (initialMessage.notification != null) {
          if (initialMessage.notification!.title != null) {
            combined['notification_title'] = initialMessage.notification!.title;
          }
          if (initialMessage.notification!.body != null) {
            combined['notification_body'] = initialMessage.notification!.body;
          }
        }
        if (combined.isNotEmpty) {
          pendingData = combined;
        }
      }

      // Clear cached notification so it is not processed repeatedly
      FirebaseApi.pendingNotificationData = null;
      await LocalPreference.clearPendingNotification();

      void routePendingNotification() {
        if (pendingData != null && pendingData.isNotEmpty) {
          log("Dispatching cold-start pending notification: $pendingData");
          Future.delayed(const Duration(milliseconds: 1000), () {
            FirebaseApi.handleNotificationRouting(pendingData);
          });
        }
      }

      if (isExpired) {
        await LocalPreference.clearPreferences();
        Get.off(() => LoginScreen());
      } else if (profile.roles!.any((v) => v == "SECURITY_GUARD")) {
        Get.off(() => SecurityBottomNavigationScreen());
        routePendingNotification();
      } else {
        if (profile.roles!.any((v) => v == "STAFF")) {
          Get.off(() => StaffBottomNavigationScreen());
        } else {
          Get.off(() => BottomNavigationScreen());
        }
        routePendingNotification();
      }
    } catch (e) {
      await LocalPreference.clearPreferences();
      Get.off(() => LoginScreen());
    }
  }

  Future _startBiometricFlow() async {
    // Check if device has authentication configured
    final bool hasAuth = await _authService.hasAuthenticationConfigured();

    if (!hasAuth) {
      // No authentication available on device, skip biometric and proceed
      checkLogin();
      return;
    }

    // Device has authentication configured, attempt to authenticate
    final bool isAuthenticated =
        await _authService.authenticateWithDeviceCredential();

    if (isAuthenticated) {
      checkLogin();
    } else {
      // Authentication failed (user cancelled or failed), show retry
      _showRetryDialog();
    }
  }

  void _showRetryDialog() {
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: TText('Authentication required'),
          content: TText('Authentication failed. Please try again.'),
          actions: [
            TextButton(
              onPressed: () async {
                final ok =
                    await _authService.authenticateWithDeviceCredential();
                if (ok) {
                  if (Get.isDialogOpen == true) Get.back();
                  checkLogin();
                }
              },
              child: TText('Retry'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> tokenUpdate() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      log("FCM Token: $token");
      if (token != null && token.isNotEmpty) {
        await FirebaseApi.registerDeviceToken(token);
      }
    } catch (e) {
      log("FCM Token Register Error: $e");
    }
  }
}
