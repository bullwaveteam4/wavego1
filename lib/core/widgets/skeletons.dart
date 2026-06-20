import 'package:flutter/material.dart';

import 'shimmer_loading.dart';

/// A skeleton list-tile placeholder used while data loads.
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: const <Widget>[
            ShimmerBox(height: 52, width: 52, radius: 14),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShimmerBox(height: 14, width: 160),
                  SizedBox(height: 10),
                  ShimmerBox(height: 12, width: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A skeleton card placeholder.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 120});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: ShimmerBox(height: height, radius: 16),
    );
  }
}

/// A full screen of skeleton tiles.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: itemCount,
      itemBuilder: (BuildContext _, int _) => const SkeletonListTile(),
    );
  }
}
