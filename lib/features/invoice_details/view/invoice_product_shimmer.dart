import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoiceProductShimmer extends StatelessWidget {
  const InvoiceProductShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ShimmerListView(
        count: 20,
        spaceBetweenItems: 8,
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppState.appColor.surfaceLight,
            borderRadius: BorderRadiusGeometry.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(child: ShimmerWidget(height: 16, width: double.maxFinite, radius: 8)),
                  AppSpacing.w8,
                  const ShimmerWidget(height: 16, width: 80, radius: 8),
                ],
              ),
              AppSpacing.h12,
              Row(
                children: [
                  const Expanded(child: ShimmerWidget(height: 16, width: double.maxFinite, radius: 8)),
                  AppSpacing.w8,
                  const Expanded(child: ShimmerWidget(height: 16, width: double.maxFinite, radius: 8)),
                ],
              ),
              AppSpacing.h12,
              Row(
                children: [
                  const ShimmerWidget(height: 30, width: 30, radius: 15),
                  AppSpacing.w8,
                  const Expanded(child: ShimmerWidget(height: 30, width: double.maxFinite, radius: 15)),
                  AppSpacing.w8,
                  const ShimmerWidget(height: 30, width: 30, radius: 15),
                  AppSpacing.w8,
                  const ShimmerWidget(height: 16, width: 110, radius: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
