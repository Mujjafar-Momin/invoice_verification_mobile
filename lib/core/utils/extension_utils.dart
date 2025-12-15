import 'package:flutter/services.dart';
import 'package:invoice_verification_mobile/core/core.dart';
import 'package:invoice_verification_mobile/packages.dart';

extension SizedBoxExtension on int {
  SizedBox get h => SizedBox(height: toDouble());

  SizedBox get w => SizedBox(width: toDouble());
}

extension PriorityExtension on InvoicePriority {
  Color get color {
    switch (this) {
      case InvoicePriority.high:
        return AppState.appColor.errorBase;
      case InvoicePriority.medium:
        return AppState.appColor.successBase;
      case InvoicePriority.low:
        return AppState.appColor.warningBase;
    }
  }

  int get value {
    switch (this) {
      case InvoicePriority.high:
        return 1;
      case InvoicePriority.medium:
        return 2;
      case InvoicePriority.low:
        return 3;
    }
  }

  Color get textColor {
    switch (this) {
      case InvoicePriority.high:
        return AppState.appColor.errorDark;
      case InvoicePriority.medium:
        return AppState.appColor.successDark;
      case InvoicePriority.low:
        return AppState.appColor.warningDark;
    }
  }

  PhosphorIconData get icon {
    switch (this) {
      case InvoicePriority.high:
        return PhosphorIconsFill.caretUp;
      case InvoicePriority.medium:
        return PhosphorIconsFill.square;
      case InvoicePriority.low:
        return PhosphorIconsFill.caretDown;
    }
  }
}

extension ScanStatusParsing on String {
  ScanStatus toScanStatus() {
    switch (this) {
      case 'success':
        return ScanStatus.success;
      case 'auto_confirm':
        return ScanStatus.autoConfirm;
      case 'auto_fallback':
        return ScanStatus.autoFallback;
      case 'manual':
        return ScanStatus.manual;
      case 'auto_multi':
        return ScanStatus.autoMulti;
      default:
        return ScanStatus.defaultStatus;
    }
  }
}

extension ScanStatusExtension on ScanStatus {
  String get value {
    switch (this) {
      case ScanStatus.success:
        return 'success';
      case ScanStatus.autoConfirm:
        return 'auto_confirm';
      case ScanStatus.autoFallback:
        return 'auto_fallback';
      case ScanStatus.manual:
        return 'manual';
      case ScanStatus.autoMulti:
        return 'auto_multi';
      case ScanStatus.defaultStatus:
        return '';
    }
  }
}

/// Formatter to remove only leading spaces from a TextField input
class NoLeadingSpaceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    // Remove only leading spaces
    final newText = text.replaceFirst(RegExp(r'^\s+'), '');

    // If no change, return as is
    if (text == newText) return newValue;

    // Adjust cursor position based on removed leading spaces
    final offsetCorrection = text.length - newText.length;
    final newOffset = (newValue.selection.baseOffset - offsetCorrection).clamp(0, newText.length);

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }
}

/// Formatter to allow only digits in a TextField input
class OnlyDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    // Keep only digits (0–9)
    final newText = text.replaceAll(RegExp(r'[^0-9]'), '');

    // If no change, return as is
    if (text == newText) return newValue;

    // Adjust cursor position based on removed non-digit characters
    final offsetCorrection = text.length - newText.length;
    final newOffset = (newValue.selection.baseOffset - offsetCorrection).clamp(0, newText.length);

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }
}

/// Formatter to allow only valid MRP values (numbers with up to two decimal places)
class MRPInputFormatter extends TextInputFormatter {
  final RegExp _regex = RegExp(r'^\d*\.?\d{0,2}$');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    // If matches pattern, allow input
    if (_regex.hasMatch(text)) {
      return newValue;
    }

    // Otherwise, keep the old value (reject invalid input)
    return oldValue;
  }
}
