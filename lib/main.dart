import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:umeed_app/data/services/firebase_auth_service.dart';
import 'package:umeed_app/data/repositories/auth_repository_impl.dart';
import 'package:umeed_app/app/routes.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/controllers/theme_controller.dart';
import 'package:umeed_app/data/services/dashboard_sync_service.dart';
import 'package:umeed_app/features/startup/logic.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform != TargetPlatform.windows) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    debugPrint("✅ Firebase Initialized Successfully with Persistence");
  } else {
    debugPrint(
        "⚠️ Firebase initialization skipped (Web/Windows not configured)");
  }

  // Dependency Injection
  Get.put(FirebaseAuthService());
  Get.put(AuthRepositoryImpl(Get.find()));
  Get.put(UserController(Get.find()), permanent: true);
  Get.put(ThemeController(), permanent: true);
  Get.put(StartupLogic(), permanent: true);

  runApp(const MyApp());
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final userId = UserController.to.user?.uid;
      if (userId != null) {
        debugPrint("WAVE: App Resumed. Triggering background sync...");
        DashboardSyncService.instance.syncOnResume(userId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UMEED App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: AppRoutes.startup,
      getPages: AppRoutes.routes,
    );
  }
}
