import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoicesShimmer extends StatelessWidget {
  const InvoicesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ShimmerListView(
        count: 20,
        spaceBetweenItems: 8,
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppState.appColor.surfaceLight,
            borderRadius: BorderRadiusGeometry.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(child: ShimmerWidget(height: 14, width: double.maxFinite, radius: 8)),
                  AppSpacing.w8,
                  const ShimmerWidget(height: 14, width: 80, radius: 8),
                ],
              ),
              AppSpacing.h8,
              Row(
                children: [
                  ImageView(
                    imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.calendarDots),
                    height: 14,
                    color: AppState.appColor.iconSecondary,
                    width: 14,
                  ),
                  AppSpacing.w4,
                  const Expanded(child: ShimmerWidget(height: 14, width: double.maxFinite, radius: 8)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
