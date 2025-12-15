import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class ProductTile extends StatefulWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onMinus,
    required this.onPlus,
    required this.onDelete,
    this.onChanged,
  });

  final ResInvoiceProduct product;
  final Function() onMinus;
  final Function() onPlus;
  final Function() onDelete;
  final Function(String)? onChanged;

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.product.scannedQty.toInt().toString());
  }

  @override
  void didUpdateWidget(covariant ProductTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.product.scannedQty.toString()) {
      _controller.text = widget.product.scannedQty.toInt().toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: widget.product.productColor.$2),
        color: widget.product.productColor.$1,
        borderRadius: BorderRadiusGeometry.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Product Name: ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
              ),
              Expanded(
                child: Text(
                  "${widget.product.productName}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppState.appTextStyle.body2Medium,
                ),
              ),
              if (widget.product.manuallyAdded) ...[
                GestureDetector(
                  onTap: () {
                    AppBottomSheet.showConfirmationSheet(
                      title: 'Delete Product',
                      subTitle: 'Are you sure you want to delete product?',
                      primaryButtonText: 'Yes, Delete',
                      secondaryButtonText: 'Cancel',
                      onConfirm: () {
                        widget.onDelete.call();
                      },
                    );
                  },
                  child: ImageView(
                    imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsBold.trash),
                    color: AppState.appColor.errorBase,
                  ),
                ),
              ],
            ],
          ),
          AppSpacing.h12,
          Row(
            children: [
              Text(
                "Batch: ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
              ),
              Expanded(
                child: Text(
                  "${widget.product.batchNumber}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppState.appTextStyle.body2Medium,
                ),
              ),
            ],
          ),
          AppSpacing.h12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Expiry Date: ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
              ),
              Text(
                "${widget.product.expiryDate}",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppState.appTextStyle.body2Medium,
              ),
              const Spacer(),
              if (AppStorage.userSetting?.showProductQty ?? false) ...[
                Text(
                  "Total Qty: ",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
                ),
                Text(
                  "${widget.product.actualQty.toInt()}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppState.appTextStyle.body2Medium,
                ),
              ],
            ],
          ),
          AppSpacing.h16,
          Row(
            children: [
              if (AppStorage.userSetting?.updateQuantityEnabled ?? true) ...[
                IconButton(
                  onPressed: () {
                    widget.onMinus.call();
                    _controller.text = widget.product.scannedQty.toInt().toString();
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: AppState.appColor.primary,
                    minimumSize: const Size(24, 24),
                  ),
                  icon: ImageView(
                    imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsBold.minus),
                    color: AppState.appColor.grey100,
                    width: 18,
                    height: 18,
                  ),
                ),
                AppSpacing.w8,
              ],
              Expanded(
                child: TextFormField(
                  controller: _controller,
                  readOnly: !(AppStorage.userSetting?.updateQuantityEnabled ?? false),
                  textAlign: TextAlign.center,
                  onChanged: (value) {
                    widget.onChanged?.call(value);
                  },
                  decoration: InputDecoration(
                    hintText: '0',
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppState.appColor.primary),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppState.appColor.primary),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppState.appColor.primary),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppState.appColor.primary),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppState.appColor.primary),
                    ),
                  ),
                  inputFormatters: [NoLeadingSpaceFormatter(), OnlyDigitsFormatter()],
                  keyboardType: const TextInputType.numberWithOptions(decimal: false),
                ),
              ),
              if (AppStorage.userSetting?.updateQuantityEnabled ?? true) ...[
                AppSpacing.w8,
                IconButton(
                  onPressed: () {
                    widget.onPlus.call();
                    _controller.text = widget.product.scannedQty.toInt().toString();
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: AppState.appColor.primary,
                    minimumSize: const Size(24, 24),
                  ),
                  icon: ImageView(
                    imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsBold.plus),
                    color: AppState.appColor.grey100,
                    width: 18,
                    height: 18,
                  ),
                ),
              ],
              AppSpacing.w16,
              Text(
                "MRP: ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
              ),
              Text(
                "₹ ${widget.product.mrp}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppState.appTextStyle.body2Medium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
