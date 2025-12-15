import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class InvoiceTile extends StatelessWidget {
  final ResInvoice invoice;
  final VoidCallback? onTap;
  final VoidCallback? onRefresh;

  const InvoiceTile({super.key, required this.invoice, this.onTap, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap?.call();
        AppRoutingUtils.toInvoiceDetailsScreen({'invoice': invoice})?.then((value) {
          if (value != null && value == 'success') {
            Future.delayed(const Duration(milliseconds: 1000), () {
              onRefresh?.call();
            });
          }
        });
      },
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(color: AppState.appColor.surfaceLight, borderRadius: BorderRadius.circular(12)),
            padding: invoice.isVerified ? const EdgeInsets.fromLTRB(16, 26, 16, 16) : const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        invoice.invoiceNo.isNotEmpty ? invoice.invoiceNo : "--",
                        style: AppState.appTextStyle.body3Medium,
                        maxLines: 1,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: invoice.invoicePriority.color.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ImageView(
                            imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsFill.broadcast),
                            color: invoice.invoicePriority.textColor,
                            height: 14,
                            width: 14,
                          ),
                          AppSpacing.w4,
                          Text(
                            invoice.priority.capitalizeFirst ?? '-',
                            style: AppState.appTextStyle.captionMedium.copyWith(
                              color: invoice.invoicePriority.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                    Expanded(
                      child: Text(invoice.formattedInvoiceDate, style: AppState.appTextStyle.body3Medium, maxLines: 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (invoice.isVerified)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppState.appColor.successBase,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                ),
                child: Text(
                  'Verified',
                  style: AppState.appTextStyle.body3Regular.copyWith(fontSize: 12, color: AppState.appColor.grey100),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
