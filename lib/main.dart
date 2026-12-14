// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/pushNotification/firebase_api.dart';
import 'package:konstruct/route/routes.dart';
import 'constant/color_constant.dart';
import 'firebase_options.dart';
import 'language/language_controller.dart';
import 'src/project/model/flat_level_model.dart';
import 'src/project/model/tower_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(LanguageGetxController());
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  await FirebaseApi().initPushNotification();

  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);

  // Register all adapters
  Hive.registerAdapter(TowerModelAdapter());
  Hive.registerAdapter(ZonesAdapter());
  Hive.registerAdapter(FlatLevelModelAdapter());
  Hive.registerAdapter(FlatsAdapter());
  Hive.registerAdapter(FlattypeAdapter());

  // Open boxes with proper types
  await Hive.openBox<TowerModel>('towersBox');
  await Hive.openBox<List>('towerFloorsBox');
  // Open new checklist boxes
  await Hive.openBox('assignedChecklistsBox');
  await Hive.openBox('availableChecklistsBox');
  await Hive.openBox('roomTypesBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: ThemeData(
        fontFamily: "Inter",
        dividerColor: Colors.transparent,
        scaffoldBackgroundColor: ColorConstant.white,
      ),
      title: 'Konstruct',
      locale: const Locale('en'),
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.splash,
      getPages: Routes.pages,
    );
  }
}
