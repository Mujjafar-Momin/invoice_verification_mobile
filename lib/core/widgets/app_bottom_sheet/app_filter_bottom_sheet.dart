import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class AppFilterBottomSheet extends StatefulWidget {
  final void Function()? onClear;
  final void Function()? onApply;
  final List<MasterFilter> list;
  final double? height;
  final Filter? prevSelected;

  const AppFilterBottomSheet({
    super.key,
    required this.list,
    this.onClear,
    this.onApply,
    this.height,
    this.prevSelected,
  });

  @override
  State<AppFilterBottomSheet> createState() => _AppFilterBottomSheetState();
}

class _AppFilterBottomSheetState extends State<AppFilterBottomSheet> {
  MasterFilter? selectedMultiFilter;

  @override
  void initState() {
    super.initState();
    selectedMultiFilter = widget.list.first;
    selectedMultiFilter?.selectedFilter = widget.prevSelected;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 0, 10),
          child: Text(
            'Filter by',
            style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w500, fontSize: 20),
          ),
        ),
        const AppHorizontalDivider(height: 1, thickness: 1),
        20.h,
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                flex: 1,
                child: ListView.builder(
                  itemCount: widget.list.length,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, index) {
                    final model = widget.list[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMultiFilter = model;
                          selectedMultiFilter?.selectedFilter = model.selectedFilter;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 0, 20),
                        decoration: BoxDecoration(
                          color: model == selectedMultiFilter
                              ? AppState.appColor.primary.withValues(alpha: .1)
                              : Colors.transparent,

                          border: Border(
                            right: BorderSide(
                              width: 4,
                              color: model == selectedMultiFilter ? AppState.appColor.primary : Colors.transparent,
                            ),
                          ),
                        ),
                        child: Text(
                          model.name,
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            color: model == selectedMultiFilter
                                ? AppState.appColor.primary
                                : AppState.appColor.textSecondary,
                            fontWeight: model == selectedMultiFilter ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const VerticalGreyLine(),
              if (selectedMultiFilter != null)
                Expanded(
                  flex: 3,
                  child: ListView.separated(
                    separatorBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                      child: const AppHorizontalDivider(height: 1, thickness: 1),
                    ),
                    itemCount: selectedMultiFilter!.filters.length,
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, ind) {
                      final subModel = selectedMultiFilter!.filters[ind];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                        title: Text(
                          subModel.name,
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: selectedMultiFilter?.selectedFilter == subModel
                                ? FontWeight.w600
                                : FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            selectedMultiFilter?.selectedFilter = subModel;
                            subModel.isSelected = true;
                          });
                        },
                        trailing: Radio<Filter>(
                          value: subModel,
                          activeColor: AppState.appColor.primary,
                          groupValue: selectedMultiFilter?.selectedFilter,
                          onChanged: (value) {
                            setState(() {
                              selectedMultiFilter?.selectedFilter = value;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        Divider(color: AppState.appColor.background, height: 0),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    backgroundColor: AppState.appColor.buttonTertiaryBase,
                    textColor: AppState.appColor.textPrimary,
                    borderColor: AppState.appColor.buttonTertiaryBase,
                    onPressed: () {
                      widget.list.forEach((element) {
                        element.selectedFilter = null;
                      });
                      setState(() {});
                      widget.onClear?.call();
                    },
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    title: "Reset",
                  ),
                ),
                10.w,
                Expanded(
                  child: AppButton(
                    onPressed: () {
                      Get.back();
                      widget.onApply?.call();
                    },
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    title: "Apply",
                    textColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(color: AppState.appColor.background, height: 0),
      ],
    );
  }
}
