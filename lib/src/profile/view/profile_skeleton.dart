import 'package:conceps/src/common/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Center(
            child: LoadingSkeleton(height: 120, width: 120, borderRadius: 60),
          ),
          const SizedBox(height: 25),
          const LoadingSkeleton(height: 30, width: 200),
          const SizedBox(height: 8),
          const LoadingSkeleton(height: 16, width: 150),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              children: [
                _buildSkeletonItem(),
                const Divider(height: 30),
                _buildSkeletonItem(),
                const Divider(height: 30),
                _buildSkeletonItem(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonItem() {
    return Row(
      children: [
        const LoadingSkeleton(height: 42, width: 42, borderRadius: 12),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            LoadingSkeleton(height: 10, width: 60),
            SizedBox(height: 5),
            LoadingSkeleton(height: 14, width: 120),
          ],
        ),
      ],
    );
  }
}
