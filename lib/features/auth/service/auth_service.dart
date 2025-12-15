import 'dart:convert';

import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AuthService {
  /// login() -> Authenticates a user with the provided username and password.
  Future<ResUser?> login({required String username, required String password}) async {
    try {
      JsonPayLoad body = {"username": username, "password": password};
      final response = await ApiNetwork.postData<ResBaseModel>(EndpointConstants.login, body, ResBaseModel.fromJson);
      return response.resUser;
    } on Exception catch (e, s) {
      AppLogger.print('AuthService()--> login()-->$e $s');
      return null;
    }
  }

  /// refreshToken() -> Refreshes the authentication token using the stored refresh token.
  Future<String?> refreshToken() async {
    try {
      JsonPayLoad body = {"refresh_token": AppStorage.userDetails?.refreshToken ?? ''};
      final response = await ApiNetwork.postData<ResBaseModel>(
        EndpointConstants.refreshToken,
        body,
        ResBaseModel.fromJson,
      );
      final userDetails = AppStorage.userDetails;
      if (userDetails != null) {
        userDetails.accessToken = response.resUser?.accessToken;
        ApiNetwork.token = response.resUser?.accessToken ?? "";
        await AppStorage.write(AppStorageKeys.userData, jsonEncode(userDetails.toJson()));
      } else {
        AppLogger.print('AuthService()--> logOut()--> Due to user details null');
        AppStorage.logOut();
      }
      return response.resUser?.accessToken ?? '';
    } on Exception catch (e, s) {
      AppStorage.logOut();
      AppLogger.print('AuthService()--> refreshToken()-->$e $s');
      return null;
    }
  }

  /// checkHealth() -> Checks the health status of the API.
  Future<bool> checkHealth() async {
    try {
      final response = await ApiNetwork.getData(EndpointConstants.health, ResHealth.fromJson);
      return response.status == 'success';
    } on Exception catch (e, s) {
      AppLogger.print('AuthService()--> checkHealth()-->$e $s');
      return false;
    }
  }
}
