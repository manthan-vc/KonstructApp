// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/Ncr/NcrDetails/ncrDetails.dart';
import 'package:konstruct/src/explore/screen/SafePermit/RaiseSafePermitDetails/raiseSafePermitDetails.dart';
import 'package:konstruct/src/explore/screen/new_forms/controller/manual_checklist_controller.dart';
import 'package:konstruct/src/explore/screen/new_forms/screen/new_form_question_screen.dart';
import 'package:konstruct/src/explore/screen/new_forms/screen/new_form_screen.dart';
import 'package:konstruct/src/explore/screen/observation/observation_item_detail_screen.dart';
import 'package:konstruct/src/home/model/checklist_details_screen.dart';
import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
  log('FCM Background Message Received: ${message.messageId}');
  log('Title: ${message.notification?.title ?? message.data['title']}');
  log('Body: ${message.notification?.body ?? message.data['body']}');
  log('Payload: ${message.data}');

  // If message.notification is null, it's a data-only payload.
  // Google Play Services does NOT show a notification in the system drawer automatically.
  // We must show it via FlutterLocalNotificationsPlugin!
  if (message.notification == null) {
    final String? title = message.data['title'] ??
        message.data['heading'] ??
        message.data['subject'];
    final String? body = message.data['body'] ??
        message.data['message'] ??
        message.data['description'] ??
        message.data['content'];

    if (title != null || body != null) {
      final localNotification = FlutterLocalNotificationsPlugin();
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings initSettings =
          InitializationSettings(android: androidSettings);
      await localNotification.initialize(settings: initSettings);

      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notification',
        description: 'This channel is used for important notification',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

      await localNotification
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      await localNotification.show(
        id: message.hashCode,
        title: title ?? 'Konstruct',
        body: body ?? '',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            enableVibration: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }
}

class FirebaseApi {
  static Map<String, dynamic>? pendingNotificationData;
  final _firebaseMessaging = FirebaseMessaging.instance;
  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notification',
    description: 'This channel is used for important notification',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  final localNotification = FlutterLocalNotificationsPlugin();

  Future<void> initPushNotification() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Create the channel on the device (Required for Android 8.0+)
    await localNotification
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // Request Android 13+ Notification Permission (Mandatory for API 33+)
    await localNotification
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Request iOS & FCM permission
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    log('FCM Notification permission status: ${settings.authorizationStatus}');

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log("FCM message opened from background app state: ${message.data}");
      final Map<String, dynamic> combined =
          Map<String, dynamic>.from(message.data);
      if (message.notification != null) {
        if (message.notification!.title != null) {
          combined['title'] ??= message.notification!.title;
        }
        if (message.notification!.body != null) {
          combined['body'] ??= message.notification!.body;
        }
      }
      handleNotificationRouting(combined);
    });

    // Cache cold start from FCM initialMessage (capture both data and title/body)
    try {
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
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
        pendingNotificationData = combined;
        await LocalPreference.savePendingNotification(combined);
        log("FCM cold start message cached: $pendingNotificationData");
      }
    } catch (e) {
      log("Error fetching FCM getInitialMessage: $e");
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final List<DarwinNotificationCategory> darwinNotificationCategories =
        <DarwinNotificationCategory>[];
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      notificationCategories: darwinNotificationCategories,
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(defaultActionName: 'Open notification');
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
      linux: initializationSettingsLinux,
    );

    await localNotification.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (payload) async {
        if (payload.payload != null) {
          try {
            final dynamic decoded = jsonDecode(payload.payload!);
            log('Notification clicked decoded: $decoded');
            final Map<String, dynamic> data = (decoded is Map<String, dynamic>)
                ? decoded
                : (decoded['data'] is Map
                    ? Map<String, dynamic>.from(decoded['data'])
                    : {});
            handleNotificationRouting(data);
          } catch (e) {
            log('Notification click parse error: $e');
          }
        }
      },
    );

    // Cache cold start from local notification launch if any
    try {
      final launchDetails =
          await localNotification.getNotificationAppLaunchDetails();
      if (launchDetails != null &&
          launchDetails.didNotificationLaunchApp &&
          launchDetails.notificationResponse?.payload != null) {
        final dynamic decoded =
            jsonDecode(launchDetails.notificationResponse!.payload!);
        final Map<String, dynamic> data = (decoded is Map<String, dynamic>)
            ? decoded
            : (decoded['data'] is Map
                ? Map<String, dynamic>.from(decoded['data'])
                : {});
        if (data.isNotEmpty) {
          pendingNotificationData = data;
          await LocalPreference.savePendingNotification(data);
          log("Local notification cold start payload cached: $pendingNotificationData");
        }
      }
    } catch (e) {
      log("Error fetching getNotificationAppLaunchDetails: $e");
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final String? title = notification?.title ?? message.data['title'];
      final String? body =
          notification?.body ?? message.data['body'] ?? message.data['message'];

      if (title == null && body == null) return;

      final Map<String, dynamic> combined =
          Map<String, dynamic>.from(message.data);
      if (title != null) combined['title'] ??= title;
      if (body != null) combined['body'] ??= body;

      localNotification.show(
        id: notification?.hashCode ?? message.hashCode,
        title: title ?? 'Konstruct',
        body: body ?? '',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            enableVibration: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(combined),
      );
    });
  }

  Future<void> initNotification(RemoteMessage? initialMessage) async {
    // 1. Setup local notifications & channel & request permissions
    await initPushNotification();

    // 2. Get FCM Token
    final fCMToken = await _firebaseMessaging.getToken();
    log('====================================================');
    log('>>> FCM TOKEN: $fCMToken <<<');
    log('====================================================');

    // 3. Listen for token refreshes
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      log('FCM Token Refreshed: $newToken');
      registerDeviceToken(newToken);
    });

    // 4. Register device token with backend
    if (fCMToken != null && fCMToken.isNotEmpty) {
      await registerDeviceToken(fCMToken);
    }
  }

  static Future<void> registerDeviceToken(String token) async {
    try {
      final bool isAndroid = Platform.isAndroid;
      final String platform = isAndroid ? "android" : "ios";

      // 1. Register to checklists notification devices endpoint
      final urlChecklists = ApplicationUrl.firebaseToken;
      final bodyChecklists = {
        "fcm_token": token,
        "platform": platform,
      };
      final response1 =
          await postHttpToken(urlChecklists, jsonEncode(bodyChecklists));
      log("FCM Token Register (Checklists) Status: ${response1.statusCode}, Body: ${response1.body}");

      // 2. Register to users devices endpoint (used by web app / user model)
      final urlUsers = ApplicationUrl.userDeviceRegister;
      final bodyUsers = {
        "token": token,
        "platform": platform,
      };
      final response2 = await postHttpToken(urlUsers, jsonEncode(bodyUsers));
      log("FCM Token Register (Users) Status: ${response2.statusCode}, Body: ${response2.body}");
    } catch (e) {
      log("FCM Token Register Error: $e");
    }
  }

  Future<void> pdfDownloadNotification() async {
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings();

    InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await localNotification.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final filePath = response.payload;
        if (filePath != null) {
          // OpenFile.open(filePath);
        }
      },
    );
  }

  Future<void> showTestNotification() async {
    await localNotification.show(
      id: DateTime.now().millisecond,
      title: 'Konstruct Test Notification',
      body: 'Notifications are configured and working properly on your device!',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  Future<void> showTestPermitNotification({dynamic permitId = 1047}) async {
    await localNotification.show(
      id: DateTime.now().millisecond,
      title: 'Test Permit #$permitId Notification',
      body: 'Tap this notification to test deep linking to Permit #$permitId',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode({
        'module': 'permit',
        'id': permitId.toString(),
      }),
    );
  }

  Future<void> showTestQcFormNotification({dynamic formId = '1'}) async {
    await localNotification.show(
      id: DateTime.now().millisecond,
      title: 'Test QC Form #$formId Notification',
      body: 'Tap this notification to test deep linking to QC Form #$formId questions',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode({
        'module': 'form',
        'id': formId.toString(),
        'form_id': formId.toString(),
      }),
    );
  }

  Future<String?> getFcmToken() async {
    return await _firebaseMessaging.getToken();
  }

  static void handleNotificationRouting(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) {
      log('FCM routing skipped: data is empty');
      return;
    }
    log('FCM Handling notification routing with data: $data');

    // 1. Normalize nested payload if stringified or nested inside data/payload/meta
    Map<String, dynamic> payload = Map<String, dynamic>.from(data);
    if (data['data'] is Map<String, dynamic>) {
      payload.addAll(data['data'] as Map<String, dynamic>);
    } else if (data['data'] is String) {
      try {
        final decoded = jsonDecode(data['data']);
        if (decoded is Map) {
          payload.addAll(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }

    if (data['payload'] is Map<String, dynamic>) {
      payload.addAll(data['payload'] as Map<String, dynamic>);
    } else if (data['payload'] is String) {
      try {
        final decoded = jsonDecode(data['payload']);
        if (decoded is Map) {
          payload.addAll(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }

    // 2. Extract module identifier (case-insensitive)
    final String rawModule = (payload['module'] ??
            payload['type'] ??
            payload['notification_type'] ??
            payload['category'] ??
            payload['screen'] ??
            payload['action'] ??
            '')
        .toString()
        .toLowerCase()
        .trim();

    // 3. Extract target ID from specific entity keys first, falling back to generic id
    final dynamic rawId = payload['form_id'] ??
        payload['formId'] ??
        payload['manual_checklist_id'] ??
        payload['manualChecklistId'] ??
        payload['permit_id'] ??
        payload['permitId'] ??
        payload['observation_id'] ??
        payload['observationId'] ??
        payload['ncr_id'] ??
        payload['ncrId'] ??
        payload['checklist_id'] ??
        payload['checklistId'] ??
        payload['item_id'] ??
        payload['itemId'] ??
        payload['record_id'] ??
        payload['target_id'] ??
        payload['id'] ??
        payload['pk'];

    String? idStr = rawId?.toString().trim();

    // 4. Fallback: inspect notification title and body if module or id is missing
    final String titleText =
        (payload['title'] ?? payload['notification_title'] ?? '').toString();
    final String bodyText = (payload['body'] ??
            payload['notification_body'] ??
            payload['message'] ??
            '')
        .toString();
    final String fullText = '$titleText $bodyText'.toLowerCase();

    if (idStr == null || idStr.isEmpty) {
      // Look specifically for #1234 or form 1234 or permit 1234 (avoid matching 4-digit years like 2026)
      final match = RegExp(
              r'(?:#|form\s*[:=#]?\s*|qc\s*[:=#]?\s*|permit\s*[:=#]?\s*|ncr\s*[:=#]?\s*|obs(?:ervation)?\s*[:=#]?\s*|id\s*[:=#]\s*)(\d+)',
              caseSensitive: false)
          .firstMatch(fullText);
      if (match != null) {
        idStr = match.group(1);
      }
    }

    bool isPermit = rawModule.contains('permit') ||
        rawModule.contains('ptw') ||
        payload.containsKey('permit_id') ||
        payload.containsKey('permitId');

    bool isObservation = rawModule.contains('observation') ||
        payload.containsKey('observation_id') ||
        payload.containsKey('observationId');

    bool isNcr = rawModule.contains('ncr') ||
        payload.containsKey('ncr_id') ||
        payload.containsKey('ncrId');

    bool isQcForm = rawModule.contains('form') ||
        rawModule.contains('qc') ||
        rawModule.contains('manual_checklist') ||
        rawModule.contains('qc_form') ||
        rawModule.contains('qcform') ||
        payload.containsKey('form_id') ||
        payload.containsKey('formId') ||
        payload.containsKey('manual_checklist_id') ||
        payload.containsKey('manualChecklistId');

    bool isChecklist = (rawModule.contains('checklist') && !isQcForm) ||
        payload.containsKey('checklist_id') ||
        payload.containsKey('checklistId');

    // Infer module from title/body if module keys were absent
    if (!isPermit && !isObservation && !isNcr && !isQcForm && !isChecklist) {
      if (fullText.contains('permit') || fullText.contains('ptw')) {
        isPermit = true;
      } else if (fullText.contains('observation')) {
        isObservation = true;
      } else if (fullText.contains('ncr')) {
        isNcr = true;
      } else if (fullText.contains('qc') ||
          fullText.contains('manual checklist') ||
          (fullText.contains('form') && !fullText.contains('platform'))) {
        isQcForm = true;
      } else if (fullText.contains('checklist')) {
        isChecklist = true;
      }
    }

    final int? parsedIntId = idStr != null ? int.tryParse(idStr) : null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isPermit) {
        final dynamic finalPermitId =
            parsedIntId ?? (idStr != null && idStr.isNotEmpty ? idStr : null);
        if (finalPermitId != null) {
          log('Routing directly to RaiseSafePermitDetails with permitId: $finalPermitId');
          // Navigate first so nothing can block screen transition
          Get.to(() => RaiseSafePermitDetails(permitId: finalPermitId));
          try {
            Get.snackbar(
              'Opening Permit #$finalPermitId',
              'Navigating to permit details screen...',
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 2),
            );
          } catch (_) {}
        } else {
          log('Permit ID is missing in payload: $payload');
        }
      } else if (isObservation) {
        final int targetItemId =
            parsedIntId ?? (idStr != null ? int.tryParse(idStr) ?? 0 : 0);
        if (targetItemId > 0) {
          log('Routing directly to ObservationItemDetailScreen with itemId: $targetItemId');
          Get.to(() => ObservationItemDetailScreen(itemId: targetItemId));
          try {
            Get.snackbar(
              'Opening Observation #$targetItemId',
              'Navigating to observation details screen...',
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 2),
            );
          } catch (_) {}
        }
      } else if (isNcr) {
        final int targetNcrId =
            parsedIntId ?? (idStr != null ? int.tryParse(idStr) ?? 0 : 0);
        if (targetNcrId > 0) {
          log('Routing directly to NcrDetails with ncrId: $targetNcrId');
          Get.to(() => NcrDetails(ncrId: targetNcrId));
          try {
            Get.snackbar(
              'Opening NCR #$targetNcrId',
              'Navigating to NCR details screen...',
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 2),
            );
          } catch (_) {}
        }
      } else if (isQcForm) {
        // Safe controller registration before navigating
        final ManualChecklistController formCtrl =
            Get.isRegistered<ManualChecklistController>()
                ? Get.find<ManualChecklistController>()
                : Get.put(ManualChecklistController());

        // Extract specific form ID (prefer entity specific keys over generic notification ID)
        String? targetFormId = (payload['form_id'] ??
                payload['formId'] ??
                payload['manual_checklist_id'] ??
                payload['manualChecklistId'] ??
                payload['checklist_id'] ??
                payload['checklistId'] ??
                payload['record_id'] ??
                payload['target_id'])
            ?.toString()
            .trim();

        final String? notifId =
            (payload['notification_id'] ?? payload['notificationId'])
                ?.toString()
                .trim();
        final String? candidateId =
            (idStr ?? payload['id']?.toString())?.trim();

        if ((targetFormId == null ||
                targetFormId.isEmpty ||
                targetFormId == '0' ||
                targetFormId == 'null') &&
            candidateId != null &&
            candidateId.isNotEmpty &&
            candidateId != '0' &&
            candidateId != 'null' &&
            candidateId != notifId) {
          targetFormId = candidateId;
        }

        if (targetFormId != null &&
            targetFormId.isNotEmpty &&
            targetFormId != '0' &&
            targetFormId != 'null') {
          final String resolvedFormId = targetFormId;
          log('Routing directly to NewFormQuestionScreen with form id: $resolvedFormId');
          Get.to(() => NewFormQuestionScreen(id: resolvedFormId));
          try {
            Get.snackbar(
              'Opening QC Form #$resolvedFormId',
              'Navigating to form questions...',
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 2),
            );
          } catch (_) {}
        } else {
          // If no specific form ID was passed in notification, check allManualList or go to NewFormScreen
          if (formCtrl.allManualList.isNotEmpty &&
              formCtrl.allManualList.first.id != null) {
            final String latestFormId =
                formCtrl.allManualList.first.id.toString();
            log('Opening latest form #$latestFormId as targetFormId was absent in notification payload');
            Get.to(() => NewFormQuestionScreen(id: latestFormId));
          } else {
            log('Routing to NewFormScreen (QC forms list)');
            Get.to(() => const NewFormScreen());
          }
        }
      } else if (isChecklist) {
        log('Routing directly to ChecklistDetailsScreen');
        Get.to(() => const ChecklistDetailsScreen());
      } else {
        log('Notification payload could not be matched to any module: $payload');
      }
    });
  }
}
