import 'package:flutter/material.dart';
import 'package:globilive/core/constants/constants.dart';
import 'package:globilive/features/short_video/viewmodel/tab_provider.dart';
import 'package:provider/provider.dart';

class FollowingForYouTabBar extends StatelessWidget {
  const FollowingForYouTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tabProvider = Provider.of<TabProvider>(context);

    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTabItem(
              context: context,
              label: "STEM",
              index: 0,
              selectedIndex: tabProvider.selectedIndex,
              onTap: () => tabProvider.updateSelectedIndex(0),
            ),
            _buildDivider(context),
            _buildTabItem(
              context: context,
              label: "Explore",
              index: 1,
              selectedIndex: tabProvider.selectedIndex,
              onTap: () => tabProvider.updateSelectedIndex(1),
            ),
            _buildDivider(context),
            _buildTabItem(
              context: context,
              label: "Following",
              index: 2,
              selectedIndex: tabProvider.selectedIndex,
              onTap: () => tabProvider.updateSelectedIndex(2),
            ),
            _buildDivider(context),
            _buildTabItem(
              context: context,
              label: "For You",
              index: 3,
              selectedIndex: tabProvider.selectedIndex,
              onTap: () => tabProvider.updateSelectedIndex(3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required BuildContext context,
    required String label,
    required int index,
    required int selectedIndex,
    required VoidCallback onTap,
  }) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? colorScheme(context).onPrimary
                    : colorScheme(context).onPrimary.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            if (isSelected)
              Container(
                height: 2.5,
                width: 20,
                decoration: BoxDecoration(
                  color: colorScheme(context).onPrimary,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      height: 18,
      width: 1,
      color: colorScheme(context).surface,
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
