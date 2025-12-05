import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class StreamCardShimmer extends StatelessWidget {
  const StreamCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      height: 180,
      decoration: BoxDecoration(color: Colors.grey[300]),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey[300],
          ),
        ),
      ),
    );
  }
}
