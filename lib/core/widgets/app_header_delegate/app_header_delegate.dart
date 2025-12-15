import 'package:invoice_verification_mobile/packages.dart';

/// AppHeaderDelegate - A delegate for creating a persistent header in a sliver-based scroll view.
class AppHeaderDelegate extends SliverPersistentHeaderDelegate {
  const AppHeaderDelegate({required this.child, this.min = 56, this.max = 56});

  final Widget child;
  final double min;
  final double max;

  @override
  double get minExtent => min;

  @override
  double get maxExtent => max;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
