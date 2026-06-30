import 'package:flutter/material.dart';
import 'package:work_space_hub/widgets/shimmer/shimmer_item.dart';

class ShimmerList extends StatelessWidget {
  final int count;
  final bool isScrollable;

  const ShimmerList({super.key, this.count = 4, this.isScrollable = false});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: !isScrollable,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      physics: isScrollable
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (context, index) {
        return const ShimmerItem();
      },
    );
  }
}
