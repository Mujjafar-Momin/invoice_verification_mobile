class AppStorageKeys {
  final String value;

  const AppStorageKeys._(this.value);

  static const language = AppStorageKeys._('language');
  static const theme = AppStorageKeys._('theme');
  static const accessToken = AppStorageKeys._('access_token');
  static const isLogin = AppStorageKeys._('is_login');
  static const userData = AppStorageKeys._('user_data');
  static const qrData = AppStorageKeys._('qr_data');
  static const invoiceId = AppStorageKeys._('invoice_id');
  static const appFlowType = AppStorageKeys._('app_flow_type');
  static const userSetting = AppStorageKeys._('user_setting');
}
