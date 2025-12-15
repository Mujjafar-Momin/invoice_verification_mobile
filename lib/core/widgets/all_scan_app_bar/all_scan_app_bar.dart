import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class AllScanAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AllScanAppBar({
    super.key,
    required this.title,
    this.onTap,
    this.showLeading = true,
    this.iconData,
    this.centerTitle,
    this.titleWidget,
    this.leadingWidth,
    this.actions,
  });

  final String title;
  final VoidCallback? onTap;
  final bool showLeading;
  final PhosphorIconData? iconData;
  final Widget? titleWidget;
  final bool? centerTitle;
  final double? leadingWidth;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: showLeading ? AppBackButton(onTap: onTap, iconData: iconData) : AppSpacing.zero,
      leadingWidth: leadingWidth,
      backgroundColor: AppState.appColor.primary,
      centerTitle: centerTitle ?? true,
      actions: actions,
      title:
          titleWidget ?? Text(title, style: AppState.appTextStyle.heading3.copyWith(color: AppState.appColor.grey100)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
