import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import 'auth_controller.dart';

class ProfileController extends ChangeNotifier {
  ProfileController({required AuthController authController})
      : _authController = authController;

  final AuthController _authController;

  UserProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _authController.loadCurrentUserProfile();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile({
    required String displayName,
    required int age,
    required String bio,
    required String favoriteStyle,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _authController.updateCurrentUserProfile(
        displayName: displayName,
        age: age,
        bio: bio,
        favoriteStyle: favoriteStyle,
      );
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
