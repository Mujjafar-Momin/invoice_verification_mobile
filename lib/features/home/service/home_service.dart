import 'dart:convert';

import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class HomeService {
  /// getUserSettings() -> Fetches user settings from the API.
  Future<ResUserSetting> getUserSettings() async {
    try {
      final response = await ApiNetwork.getData(EndpointConstants.settings, ResUserSettingMaster.fromJson);
      if (response.status == 'success') {
        AppStorage.write(AppStorageKeys.userSetting, jsonEncode(response.data.toJson()));
        return response.data;
      } else {
        return ResUserSetting.empty();
      }
    } on Exception catch (e, s) {
      AppLogger.print('AuthService()--> checkHealth()-->$e $s');
      return ResUserSetting.empty();
    }
  }
}
