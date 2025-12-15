import 'dart:convert';

import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:get_storage/get_storage.dart';

class AppStorage {
  AppStorage._();

  static final _storage = GetStorage('all_scan');

  /// Initialize GetStorage
  static Future<void> init() async {
    await GetStorage.init('all_scan');
  }

  /// Write value to storage
  static Future<void> write(AppStorageKeys key, dynamic value) async {
    await _storage.write(key.value, value);
  }

  /// Read value from storage
  static T? read<T>(AppStorageKeys key) {
    return _storage.read<T>(key.value);
  }

  /// Remove value from storage
  static Future<void> remove(AppStorageKeys key) async {
    await _storage.remove(key.value);
  }

  /// Check if a key exists
  static bool hasKey(AppStorageKeys key) {
    return _storage.hasData(key.value);
  }

  /// Clear all storage
  static Future<void> clearAll() async {
    await _storage.erase();
  }

  /// Clear all storage
  static Future<void> logOut({bool showToast = true}) async {
    clearAll();
    AppState.flowType = FlowType.idle;
    AppRoutingUtils.offAllOnboarding();
    if (showToast) AppToast.show(message: 'Un-authorized, Please re-login', type: ToastType.error);
  }

  /// App Login - Set user login state
  static Future<void> setLogin(String userData, String qrData) async {
    await write(AppStorageKeys.isLogin, true);
    await write(AppStorageKeys.userData, userData);
    await write(AppStorageKeys.qrData, qrData);
  }

  static ResUser? get userDetails {
    if (_userData.isEmpty) return null;
    return ResUser.fromJson(jsonDecode(_userData));
  }

  static ResUserSetting? get userSetting {
    if (_userSetting.isEmpty) return null;
    return ResUserSetting.fromJson(jsonDecode(_userSetting));
  }

  static ResQrData? get qrData {
    if (_qrData.isEmpty) return null;
    return ResQrData.fromJson(jsonDecode(_qrData));
  }

  /// Gives login state overall the app (true or false)
  static bool get isLogin => read<bool>(AppStorageKeys.isLogin) ?? false;

  /// Gives user data from storage
  static String get _userData => read<String>(AppStorageKeys.userData) ?? "{}";

  /// Gives user setting from storage
  static String get _userSetting => read<String>(AppStorageKeys.userSetting) ?? "{}";

  /// Gives qr data from storage
  static String get _qrData => read<String>(AppStorageKeys.qrData) ?? "{}";
}
