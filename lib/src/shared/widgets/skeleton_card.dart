import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// Widget generik untuk placeholder loading dengan efek shimmer.
class SkeletonCard extends StatelessWidget {
  final double? height;
  final double? width;
  final EdgeInsetsGeometry margin;

  const SkeletonCard({
    super.key,
    this.height,
    this.width,
    this.margin = const EdgeInsets.symmetric(vertical: 8.0),
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: margin,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(230), // PERBAIKAN
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
