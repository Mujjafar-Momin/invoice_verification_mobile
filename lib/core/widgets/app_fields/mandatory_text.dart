import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class MandatoryText extends StatelessWidget {
  const MandatoryText({super.key, required this.isMandatory, required this.title});

  final bool isMandatory;
  final String title;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.start,
      text: TextSpan(
        children: [
          TextSpan(
            text: ' $title',
            style: AppState.appTextStyle.body3Medium.copyWith(color: AppState.appColor.textSecondary),
          ),
          if (isMandatory)
            TextSpan(
              text: ' *',
              style: AppState.appTextStyle.body3Medium.copyWith(color: AppState.appColor.errorBase),
            ),
        ],
      ),
    );
  }
}
