import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/storage_keys.dart';
import '../models/user_data_model.dart';

class OnboardingLocalDataSource {
  static const String _userDataKey = StorageKeys.userData;
  static const String _onboardingCompleteKey = StorageKeys.onboardingComplete;

  final SharedPreferences _prefs;
  OnboardingLocalDataSource(this._prefs);

  Future<void> saveUserData(UserDataModel userData) async {
    await _prefs.setString(_userDataKey, jsonEncode(userData.toJson()));
  }

  Future<UserDataModel?> getUserData() async {
    final raw = _prefs.getString(_userDataKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    return UserDataModel.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<bool> isOnboardingComplete() async {
    return _prefs.getBool(_onboardingCompleteKey) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(_onboardingCompleteKey, value);
  }
}
