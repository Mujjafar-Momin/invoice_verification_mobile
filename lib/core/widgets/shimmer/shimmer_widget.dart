import 'package:flutter/material.dart';
import 'package:invoice_verification_mobile/core/constants/app_spacing.dart';
import 'package:shimmer/shimmer.dart';

/// ShimmerWidget - A widget that displays a shimmer effect
class ShimmerWidget extends StatelessWidget {
  const ShimmerWidget({super.key, required this.height, required this.width, this.radius = 8});

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      enabled: true,
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: Colors.white),
      ),
    );
  }
}

class ShimmerListView extends StatelessWidget {
  const ShimmerListView({
    super.key,
    required this.child,
    required this.count,
    this.shrinkWrap = false,
    this.scrollPhysics,
    this.primary,
    this.scrollDirection,
    this.spaceBetweenItems = 8,
    this.padding,
  });

  final Widget child;
  final int count;
  final bool shrinkWrap;
  final bool? primary;
  final double? spaceBetweenItems;
  final Axis? scrollDirection;
  final EdgeInsets? padding;
  final ScrollPhysics? scrollPhysics;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      separatorBuilder: (context, index) => AppSpacing.custom(height: spaceBetweenItems),
      physics: scrollPhysics,
      primary: primary,
      shrinkWrap: shrinkWrap,
      padding: padding ?? EdgeInsets.zero,
      itemCount: count,
      scrollDirection: scrollDirection ?? Axis.vertical,
      itemBuilder: (context, index) {
        return child;
      },
    );
  }
}

class ShimmerGridView extends StatelessWidget {
  const ShimmerGridView({
    super.key,
    required this.child,
    required this.count,
    this.shrinkWrap = false,
    this.primary,
    this.scrollDirection,
    this.padding,
    this.crossAxisSpacing = 12,
    this.mainAxisSpacing = 12,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1,
  });

  final Widget child;
  final int count;
  final bool shrinkWrap;
  final bool? primary;
  final Axis? scrollDirection;
  final EdgeInsets? padding;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final int crossAxisCount;
  final double childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      primary: primary,
      scrollDirection: scrollDirection ?? Axis.vertical,
      padding: padding ?? EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: count,
      itemBuilder: (context, index) {
        return child;
      },
    );
  }
}
