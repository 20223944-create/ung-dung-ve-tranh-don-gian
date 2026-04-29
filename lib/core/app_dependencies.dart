import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/gallery_controller.dart';
import '../services/artwork_service.dart';
import '../services/auth_service.dart';
import '../services/draft_storage_service.dart';
import '../services/profile_service.dart';
import 'firebase_bootstrap_status.dart';

class AppDependencies {
  AppDependencies({
    required this.firebaseStatus,
    required this.authService,
    required this.profileService,
    required this.artworkService,
    required this.draftStorageService,
    required this.authController,
    required this.galleryController,
    required this.dashboardController,
  });

  final FirebaseBootstrapStatus firebaseStatus;
  final AuthService authService;
  final ProfileService profileService;
  final ArtworkService artworkService;
  final DraftStorageService draftStorageService;
  final AuthController authController;
  final GalleryController galleryController;
  final DashboardController dashboardController;

  static Future<AppDependencies> create() async {
    final firebaseStatus = await _initializeFirebase();
    final preferences = await SharedPreferences.getInstance();

    final authService = AuthService(firebaseStatus: firebaseStatus);
    final profileService = ProfileService(firebaseStatus: firebaseStatus);
    final artworkService = ArtworkService(firebaseStatus: firebaseStatus);
    final draftStorageService = DraftStorageService(preferences);

    final authController = AuthController(
      authService: authService,
      profileService: profileService,
    );
    final galleryController = GalleryController(
      authService: authService,
      artworkService: artworkService,
    );
    final dashboardController = DashboardController(
      galleryController: galleryController,
      draftStorageService: draftStorageService,
    );

    return AppDependencies(
      firebaseStatus: firebaseStatus,
      authService: authService,
      profileService: profileService,
      artworkService: artworkService,
      draftStorageService: draftStorageService,
      authController: authController,
      galleryController: galleryController,
      dashboardController: dashboardController,
    );
  }

  static Future<FirebaseBootstrapStatus> _initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      return const FirebaseBootstrapStatus.ready();
    } catch (error, stackTrace) {
      debugPrint('Firebase init failed: $error');
      debugPrintStack(stackTrace: stackTrace);

      return FirebaseBootstrapStatus.unavailable(
        'Firebase chua san sang tren nen tang nay. '
        'Hay kiem tra lai file cau hinh nhu google-services.json '
        'hoac firebase_options.dart.',
      );
    }
  }
}
