import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

/// ProfileImage - A widget that displays a profile image.
class ProfileImage extends StatelessWidget {
  const ProfileImage({super.key, this.height = 48, this.width = 48, required this.imageUrl});

  final double height;
  final double width;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? ImageView(
                imageData: ImageData(type: ImageType.network, src: imageUrl),
              )
            : ImageView(
                imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.user),
                height: height,
                width: width,
              ),
      ),
    );
  }
}
