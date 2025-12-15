import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class MethodChannelService {
  MethodChannelService._privateConstructor() {
    _setupMethodCallHandler();
  }

  static final MethodChannelService _instance = MethodChannelService._privateConstructor();

  static MethodChannelService get instance => _instance;

  static const MethodChannel _channel = MethodChannel(
    'com.allscan.invoiceverification.invoice_verification_mobile/allscan_sdk',
  );

  /// Callback to notify Flutter about live capture results
  void Function(Map<String, dynamic> data)? _onCaptureResultCallback;

  /// Callback variable you can assign from your Flutter code
  void Function(Map<String, dynamic> product)? _onProductVerified;

  /// Set up method call handler ONCE - don't override it multiple times
  void _setupMethodCallHandler() {
    _channel.setMethodCallHandler((call) async {
      AppLogger.print('[MethodChannelService] Received method call: ${call.method}');

      switch (call.method) {
        case 'onProductVerified':
          AppLogger.print('[MethodChannelService] onProductVerified()--> data : ${call.arguments}');
          final dynamic arg = call.arguments;
          Map<String, dynamic> data = {};

          if (arg is String) {
            data = jsonDecode(arg) as Map<String, dynamic>;
          } else if (arg is Map) {
            data = Map<String, dynamic>.from(arg);
          } else {
            throw Exception('Unexpected argument type: ${arg.runtimeType}');
          }

          AppLogger.print('[MethodChannelService] Parsed data: $data');
          _onProductVerified?.call(data);
          break;
        case 'onCaptureResult':
          final data = Map<String, dynamic>.from(call.arguments);
          AppLogger.print('[MethodChannelService] onCaptureResult: $data');
          _onCaptureResultCallback?.call(data);
          break;

        case 'showProductSheetInCamera':
          AppLogger.print('[MethodChannelService] showProductSheetInCamera: ${call.arguments}');
          break;

        default:
          AppLogger.print('[MethodChannelService] Unhandled method: ${call.method}');
          break;
      }
    });
  }

  /// Start listening - now just sets callbacks without overriding the handler
  void startListening({
    required void Function(Map<String, dynamic>) onCaptureResult,
    required void Function(Map<String, dynamic>) onProductVerified,
  }) {
    AppLogger.print('[MethodChannelService] Setting up callbacks');
    _onCaptureResultCallback = onCaptureResult;
    _onProductVerified = onProductVerified;
  }

  /// Stop listening - clear callbacks
  void stopListening() {
    AppLogger.print('[MethodChannelService] Clearing callbacks');
    _onCaptureResultCallback = null;
    _onProductVerified = null;
  }

  /// Show Product Detail Sheet
  Future<void> showProductSheet(Map<String, dynamic> productJson) async {
    try {
      await _channel.invokeMethod('showProductSheetInCamera', jsonEncode(productJson));
    } on PlatformException catch (e) {
      AppLogger.print("Failed to open sheet: ${e.message}");
    } catch (e) {
      AppLogger.print("Unexpected error opening sheet: $e");
    }
  }

  /// Close Camera Activity
  Future<void> closeCameraActivity() async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      await _channel.invokeMethod('closeCameraActivity');
    } on PlatformException catch (e) {
      AppLogger.print("Failed to close camera activity: ${e.message}");
    } catch (e) {
      AppLogger.print("Unexpected error closing camera: $e");
    }
  }

  /// Show Toast
  Future<void> showToast(String message) async {
    try {
      await _channel.invokeMethod('showToast', message);
    } on PlatformException catch (e) {
      AppLogger.print("Failed to show toast: ${e.message}");
    } catch (e) {
      AppLogger.print("Unexpected error showing toast: $e");
    }
  }

  /// Clear All Scan Preferences
  Future<void> clearAllScanPreferences() async {
    try {
      await _channel.invokeMethod('clearAllScanPreferences');
    } on PlatformException catch (e) {
      AppLogger.print("Failed to clearAllScanPreferences: ${e.message}");
    } catch (e) {
      AppLogger.print("Unexpected error clear All Scan Preferences $e");
    }
  }

  /// Clear All Scan Preferences
  Future<void> saveUpdateQuantityEnabled() async {
    try {
      final value = AppStorage.userSetting?.updateQuantityEnabled ?? true ? '1' : '0';
      await _channel.invokeMethod('saveUpdateQuantityEnabled', value);
    } on PlatformException catch (e) {
      AppLogger.print("Failed to saveUpdateQuantityEnabled: ${e.message}");
    } catch (e) {
      AppLogger.print("Unexpected error saveUpdateQuantityEnabled $e");
    }
  }

  /// Start Scanning for all scan sdk
  Future<Map<String, dynamic>?> startMedicineScan() async {
    try {
      AppLogger.print('[MethodChannelService] Invoking startMedicineScan');
      final result = await _channel.invokeMethod('startMedicineScan');
      AppLogger.print('[MethodChannelService] startMedicineScan result: $result');

      if (result == null) {
        AppLogger.print('[MethodChannelService] Received null result');
        return null;
      }

      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      AppLogger.print('[MethodChannelService] startMedicineScan PlatformException: ${e.message}');
      AppLogger.print('[MethodChannelService] Error code: ${e.code}');
      AppLogger.print('[MethodChannelService] Error details: ${e.details}');
      return null;
    } on MissingPluginException catch (e) {
      AppLogger.print('[MethodChannelService] MissingPluginException: $e');
      AppLogger.print('[MethodChannelService] This usually means the native side is not properly registered');
      return null;
    } catch (e) {
      AppLogger.print('[MethodChannelService] Unexpected error in startMedicineScan: $e');
      return null;
    }
  }

  static Future<void> openUrl(String url) async {
    try {
      await _channel.invokeMethod('openBrowser', url);
    } on PlatformException catch (e) {
      AppLogger.print('[MethodChannelService] Unexpected error in openUrl: $e');
    }
  }
}
