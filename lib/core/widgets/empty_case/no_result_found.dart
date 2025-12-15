import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

/// NoResultsPage - Display No Results Found message with an lottie json image.
class NoResultsFound extends StatelessWidget {
  const NoResultsFound({super.key, this.message, this.height = 242, this.width = 242});

  final String? message;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ImageView(
            imageData: ImageData(type: ImageType.svg, src: AppImages.noDataFound),
            height: height,
            width: width,
          ),
          AppSpacing.h16,
          Text(
            message ?? "No result found!",
            style: AppState.appTextStyle.body1Regular.copyWith(color: AppState.appColor.textSecondary),
          ),
        ],
      ),
    );
  }
}
