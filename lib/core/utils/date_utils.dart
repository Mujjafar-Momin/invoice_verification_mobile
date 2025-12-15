import 'package:intl/intl.dart';

class DateUtils {
  /// input date format: (day/month/year)
  /// output date format: "27 Sep, 2025"
  static String dateFormatDdMmYy(String date) {
    try {
      DateTime parsedDate = DateFormat("dd/MM/yyyy").parse(date);
      return DateFormat("dd MMM, yyyy").format(parsedDate);
    } on Exception catch (_) {
      return '-';
    }
  }

  /// input date format: "invoice_date": "01-09-2025" (day-month-year),
  /// output date format: "27 Sep, 2025"
  static String dateFormatDdMmYyDash(String date) {
    try {
      DateTime parsedDate = DateFormat("dd-MM-yyyy").parse(date);
      return DateFormat("dd MMM, yyyy").format(parsedDate);
    } on Exception catch (_) {
      return '-';
    }
  }

  /// input date format: "invoice_date": "01-09-2025" (day-month-year),
  /// output date format: "09-2025" (month-year)
  static String dateFormatMmYy(String date) {
    try {
      DateTime parsedDate = DateFormat("dd-MM-yyyy").parse(date);
      return DateFormat("MM-yyyy").format(parsedDate);
    } on Exception catch (_) {
      return '';
    }
  }

  /// input date format: "invoice_date": "01-09-2025" (day-month-year),
  /// output date format: "09-2025" (month-year)
  static DateTime dateTimeFormatDdMmYy(String date) {
    try {
      DateTime parsedDate = DateFormat("dd-MM-yyyy").parse(date);
      return parsedDate;
    } on Exception catch (_) {
      return DateTime.now();
    }
  }

  /// Convert manufacturing/expiry date from "mfg: MM-YYYY" to "YYYY-MM-DD"
  /// Example input: "02-2024"
  /// Example output: "2024-02-01"
  String convertToFullDate(String inputDate) {
    final parts = inputDate.split('-');

    if (parts.length != 2) return '';

    final month = int.parse(parts[0]);
    final year = int.parse(parts[1]);

    final fullDate = DateTime(year, month, 1);

    return '${fullDate.year.toString().padLeft(4, '0')}-'
        '${fullDate.month.toString().padLeft(2, '0')}-'
        '${fullDate.day.toString().padLeft(2, '0')}';
  }
}

/// DateTimeExtensions - Extension class for DateTime to provide various date formatting methods.
extension DateTimeExtensions on DateTime {
  /// Returns the date formatted as 'MMMM yyyy' (e.g., 'April 2025')
  String get toMonthYearString => DateFormat.yMMMM().format(this);

  /// Returns the date formatted as 'yyyy-MM-dd' (e.g., '2025-04-09')
  String get toDate => DateFormat('yyyy-MM-dd').format(this);

  String get toDDMMYYDate => DateFormat('dd-MM-yyyy').format(this);

  /// Returns the date formatted as 'MMM d, y' (e.g., 'Apr 9, 2025')
  String get toFormattedString => DateFormat('MMM d, y').format(this);

  /// Returns the abbreviated month name (e.g., 'Apr')
  String get shortMonth => DateFormat('MMM').format(this);

  /// Returns the time formatted as 'h:mm a' (e.g., '4:05 PM')
  String get toTime => DateFormat('h:mm a').format(this);

  /// Returns the time formatted as 'hh:mm a' with leading zeros (e.g., '04:05 PM')
  String get toFull12HourTime => DateFormat('hh:mm a').format(this);

  /// Returns the short weekday name (e.g., 'Mon', 'Tue', 'Wed')
  String get toShortWeekday => DateFormat('EEE').format(this);

  /// Returns just the day of month (e.g., '9')
  String get dayOnly => DateFormat('d').format(this);

  /// Returns the short weekday (e.g., 'Mon', 'Tue')
  String get toOneLetterWeekday => DateFormat('E').format(this);

  /// Returns the date formatted as 'MMM dd, yyyy' (e.g., 'Apr 09, 2025')
  String get toMonthDayYear => DateFormat('MMM dd, yyyy').format(this);

  /// Returns the date formatted as 'd MMMM yyyy' (e.g., '9 April 2025')
  String get toDayMonthYear => DateFormat('d MMMM yyyy').format(this);

  /// Returns the date formatted as 'yyyy-MM' (e.g., '2025-04')
  String get toYearMonth => DateFormat('yyyy-MM').format(this);

  /// Returns the date formatted as 'dd-MMM-yyyy' (e.g., '09-Apr-2025')
  String get toDayMonthYearWithDash => DateFormat('dd-MM-yyyy').format(this);

  String get toMonthYearWithDash => DateFormat('MM-yyyy').format(this);

  /// Returns the date formatted as 'MMMM dd, yyyy' (e.g., 'August 09, 2025')
  String get toFullMonthDayYear => DateFormat('MMMM dd, yyyy').format(this);

  /// Return DateTime with only date and time as year,month,day,0,0
  DateTime get onlyDate {
    return DateTime(year, month, day);
  }

  /// Return DateTime with only Time and Date as 0,0,0,hour,minute
  DateTime get onlyTime {
    return DateTime(0, 0, 0, hour, minute);
  }

  /// Return isToday = date.isToday; // true if today is January 15, 2024
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// final date = DateTime.now().add(Duration(days: 2));
  /// final isInCurrentWeek = date.isInCurrentWeek; // true if within current week
  bool get isInCurrentWeek {
    final now = DateTime.now();
    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday % 7));
    final endOfWeek = startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    return isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
        isBefore(endOfWeek.add(const Duration(seconds: 1)));
  }

  /// final monthAbbr = date.monthAbbreviation; // "Jan"
  /// ```
  String get monthAbbreviation {
    const monthNames = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return monthNames[month];
  }

  /// final startOfWeek = date.startOfWeek;
  /// ```
  DateTime get startOfWeek {
    return subtract(Duration(days: weekday - 1));
  }

  /// final endOfWeek = date.endOfWeek;
  /// ```
  DateTime get endOfWeek {
    return add(Duration(days: 7 - weekday));
  }

  /// final firstDay = date.firstDayOfMonth; // DateTime(2024, 1, 1)
  /// ```
  DateTime get firstDayOfMonth {
    return DateTime(year, month, 1);
  }

  /// final lastDay = date.lastDayOfMonth; // DateTime(2024, 1, 31)
  /// ```
  DateTime get lastDayOfMonth {
    return DateTime(year, month + 1, 0);
  }

  /// final isYesterday = yesterday.isYesterday; // true
  /// ```
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// final isTomorrow = tomorrow.isTomorrow; // true
  /// ```
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year && month == tomorrow.month && day == tomorrow.day;
  }

  /// Returns true if this date is a weekend (Saturday or Sunday)
  /// Returns false if the date is null
  bool get isWeekend {
    return this.weekday == DateTime.saturday || this.weekday == DateTime.sunday;
  }
}

extension StringToDateExtension on String {
  static final _dashedFormat = DateFormat('yyyy-MM-dd');

  /// Parses the string using 'yyyy-MM-dd' format.
  /// Returns null if parsing fails.
  DateTime? get toDashedDate {
    try {
      return _dashedFormat.parse(this);
    } catch (_) {
      return null;
    }
  }
}

/// Extension on List<DateTime> to provide week date generation
extension WeekDatesExtensions on DateTime {
  /// Returns a list of 7 dates representing the current week
  List<DateTime> get getWeekDates {
    final startOfWeek = subtract(Duration(days: weekday - 1));
    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }
}
