import 'dart:io';

import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

/// ImageView - Display different kind of images such as png, svg, network and IconData.
class ImageView extends StatelessWidget {
  const ImageView({
    super.key,
    this.color,
    required this.imageData,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.colorFilter,
  });

  final Color? color;
  final BoxFit fit;
  final ImageData imageData;
  final double? height;
  final double? width;
  final String? placeholder;
  final ColorFilter? colorFilter;

  @override
  Widget build(BuildContext context) {
    if (imageData.type == ImageType.icon && imageData.iconData == null) {
      return AppSpacing.zero;
    }
    const validImageTypes = {ImageType.asset, ImageType.network, ImageType.svg, ImageType.file, ImageType.bytes};
    if (imageData.src == null && validImageTypes.contains(imageData.type)) {
      return AppSpacing.zero;
    }

    switch (imageData.type) {
      case ImageType.icon:
        return PhosphorIcon(imageData.iconData!, size: width ?? height, color: color);
      case ImageType.asset:
        return Image.asset(imageData.src ?? '', height: height, width: width, fit: fit, color: color);
      case ImageType.network:
        final imageWidget = CachedNetworkImage(
          imageUrl: imageData.src ?? '',
          height: height,
          width: width,
          fit: fit,
          color: color,
          fadeOutDuration: const Duration(milliseconds: 100),
          placeholder: (context, url) {
            return ShimmerWidget(height: height ?? double.maxFinite, width: width ?? double.maxFinite);
          },
          colorBlendMode: colorFilter != null ? BlendMode.srcATop : null,
          errorWidget: (context, url, error) => ImageView(
            imageData: ImageData(type: ImageType.asset, src: placeholder),
          ),
        );

        return colorFilter != null ? ColorFiltered(colorFilter: colorFilter!, child: imageWidget) : imageWidget;
      case ImageType.svg:
        return SvgPicture.asset(
          imageData.src ?? '',
          height: height,
          width: width,
          fit: fit,
          colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
        );
      case ImageType.file:
        return Image.file(File(imageData.src!), height: height, width: width, fit: fit, color: color);
      case ImageType.bytes:
        return Image.memory(imageData.bytes!, height: height, width: width, fit: fit, color: color);
    }
  }
}

/// ImageData - ImageViewer widget will required this model class to extract type of
/// widget to be shown.
class ImageData {
  ImageData({required this.type, this.src, this.iconData, this.bytes});

  ImageType type;
  String? src;
  PhosphorIconData? iconData;
  Uint8List? bytes;
}
