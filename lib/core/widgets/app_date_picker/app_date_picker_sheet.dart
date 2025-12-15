import 'package:table_calendar/table_calendar.dart' as td;
import 'package:table_calendar/table_calendar.dart';

import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppDatePickerSheet extends StatefulWidget {
  const AppDatePickerSheet({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
    required this.title,
    this.enableRange = false,
    this.onRangeSelected,
    this.rangeEnd,
    this.onReset,
    this.rangeStart,
  });

  final DateTime initialDate;
  final DateTime? rangeEnd;
  final DateTime? rangeStart;
  final Function(DateTime)? onDateSelected;
  final String title;
  final bool enableRange;
  final Function(DateTime?, DateTime?)? onRangeSelected;
  final Function? onReset;

  @override
  State<AppDatePickerSheet> createState() => _AppDatePickerSheetState();

  static void showSheet({
    required String title,
    required DateTime initialDate,
    Function(DateTime)? onDateSelected,
    Function? onReset,
    Function(DateTime?, DateTime?)? onRangeSelected,
    bool enableRange = false,
    DateTime? rangeStart,
    DateTime? rangeEnd,
  }) {
    Get.bottomSheet(
      isScrollControlled: true,
      AppExpandedBottomSheetWrapper(
        showClose: true,
        child: AppDatePickerSheet(
          initialDate: initialDate,
          onDateSelected: onDateSelected,
          title: title,
          enableRange: enableRange,
          onRangeSelected: onRangeSelected,
          rangeEnd: rangeEnd,
          rangeStart: rangeStart,
          onReset: onReset,
        ),
      ),
      enableDrag: true,
      isDismissible: true,
      barrierColor: AppState.appColor.grey1000.withValues(alpha: .1),
    );
  }
}

class _AppDatePickerSheetState extends State<AppDatePickerSheet> {
  late DateTime selectedDate;
  late DateTime focusedDate;
  DateTime? rangeStart;
  DateTime? rangeEnd;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
    focusedDate = widget.initialDate;
    rangeStart = widget.rangeStart;
    rangeEnd = widget.rangeEnd;
  }

  final List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(widget.title, style: AppState.appTextStyle.heading4),
        const AppHorizontalDivider(thickness: 2, height: 16),
        Flexible(
          flex: 2,
          child: TableCalendar(
            daysOfWeekHeight: 46,
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textSecondary),
              weekendStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textSecondary),
              decoration: BoxDecoration(
                border: Border.symmetric(horizontal: BorderSide(color: AppState.appColor.strokeBase)),
              ),
            ),
            rangeSelectionMode: widget.enableRange ? RangeSelectionMode.toggledOn : RangeSelectionMode.disabled,
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: focusedDate,
            calendarFormat: CalendarFormat.month,
            onDaySelected: widget.enableRange
                ? null
                : (selected, focused) {
                    setState(() {
                      selectedDate = selected;
                      focusedDate = focused;
                    });
                  },
            onRangeSelected: widget.enableRange
                ? (start, end, focused) {
                    setState(() {
                      rangeStart = start;
                      rangeEnd = end;
                      focusedDate = focused;
                    });
                  }
                : null,
            rangeStartDay: rangeStart,
            rangeEndDay: rangeEnd,
            selectedDayPredicate: widget.enableRange ? null : (day) => isSameDay(day, selectedDate),
            calendarStyle: td.CalendarStyle(
              defaultTextStyle: AppState.appTextStyle.body2Regular,
              weekendTextStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textPrimary),
              rangeEndTextStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textDisable),
              disabledTextStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textDisable),
              todayDecoration: BoxDecoration(
                color: AppState.appColor.primary.withValues(alpha: .2),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(color: AppState.appColor.primary, shape: BoxShape.circle),
              selectedTextStyle: AppState.appTextStyle.body2SemiBold.copyWith(color: AppState.appColor.grey100),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: false,
              leftChevronVisible: false,
              rightChevronVisible: false,
              titleTextFormatter: (e, __) => '',
            ),
            calendarBuilders: CalendarBuilders(
              headerTitleBuilder: (context, date) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppState.appColor.strokeBase),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Theme(
                        data: ThemeData(
                          scrollbarTheme: ScrollbarThemeData(
                            thumbColor: WidgetStatePropertyAll(AppState.appColor.strokeBase),
                          ),
                        ),
                        child: DropdownButton<int>(
                          menuMaxHeight: 300,
                          underline: AppSpacing.zero,
                          dropdownColor: AppState.appColor.surfaceLight,
                          borderRadius: BorderRadius.circular(8),
                          icon: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: ImageView(
                              imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.caretDown),
                              color: AppState.appColor.iconPrimary,
                            ),
                          ),
                          iconSize: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          style: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textPrimary),
                          value: date.month,
                          items: List.generate(12, (i) {
                            final monthIndex = i + 1;
                            return DropdownMenuItem(
                              value: monthIndex,
                              child: Text(
                                monthNames[i],
                                style: AppState.appTextStyle.body2Regular.copyWith(
                                  color: AppState.appColor.textPrimary,
                                ),
                              ),
                            );
                          }),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                focusedDate = DateTime(focusedDate.year, value);
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Builder(
                      builder: (context) {
                        final currentYear = DateTime.now().year;
                        final startYear = currentYear - 2;
                        final endYear = currentYear + 1;
                        final yearRange = List.generate(endYear - startYear + 1, (i) => startYear + i);

                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AppState.appColor.strokeBase),
                            borderRadius: BorderRadiusGeometry.circular(8),
                          ),
                          child: DropdownButton<int>(
                            menuMaxHeight: 300,
                            borderRadius: BorderRadius.circular(8),
                            underline: AppSpacing.zero,
                            dropdownColor: AppState.appColor.surfaceLight,
                            icon: Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: ImageView(
                                imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.caretDown),
                                color: AppState.appColor.iconPrimary,
                              ),
                            ),
                            iconSize: 18,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            style: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textPrimary),
                            value: date.year,
                            items: yearRange.map((year) {
                              return DropdownMenuItem(
                                value: year,
                                child: Text(
                                  '$year',
                                  style: AppState.appTextStyle.body3Regular.copyWith(color: Colors.black),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  focusedDate = DateTime(value, focusedDate.month);
                                });
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (widget.enableRange && rangeStart != null) ...[
          const AppHorizontalDivider(thickness: 2, height: 34),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('From : ', style: AppState.appTextStyle.body2SemiBold),
              Text(
                rangeStart != null ? '${rangeStart?.toDDMMYYDate}' : '-',
                style: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textSecondary),
              ),
              AppSpacing.w16,
              Text('To : ', style: AppState.appTextStyle.body2SemiBold),
              Text(
                rangeEnd != null ? '${rangeEnd?.toDDMMYYDate}' : '-',
                style: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textSecondary),
              ),
            ],
          ),
          const AppHorizontalDivider(thickness: 2, height: 34),
        ] else ...[
          const AppHorizontalDivider(thickness: 2, height: 24),
        ],
        Row(
          children: [
            Expanded(
              child: AppButton(
                title: 'Reset',
                backgroundColor: AppState.appColor.buttonTertiaryBase,
                textColor: AppState.appColor.textPrimary,
                borderColor: AppState.appColor.buttonTertiaryBase,
                onPressed: () {
                  setState(() {
                    selectedDate = widget.initialDate;
                    focusedDate = widget.initialDate;
                    rangeStart = null;
                    rangeEnd = null;
                  });
                  widget.onReset?.call();
                },
              ),
            ),
            AppSpacing.w16,
            Expanded(
              child: AppButton(
                title: 'Apply',
                onPressed: () {
                  if (widget.enableRange) {
                    widget.onRangeSelected?.call(rangeStart, rangeEnd);
                  } else {
                    widget.onDateSelected?.call(selectedDate);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
