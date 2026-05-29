import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      _NavItem(assetPath: 'assets/icons/home.png', label: 'Home'),
      _NavItem(assetPath: 'assets/icons/search.png', label: 'Search'),
      _NavItem(assetPath: 'assets/icons/save.png', label: 'Watchlist'),
      _NavItem(assetPath: 'assets/icons/person.png', label: 'Profile'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: AppColors.surface),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final focused = selectedIndex == index;

              final activeWidth = constraints.maxWidth * 0.44;
              final inactiveWidth = constraints.maxWidth * 0.16;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: focused ? activeWidth : inactiveWidth,
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: focused
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFD2B2FF),
                                      AppColors.accent,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accent.withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    item.assetPath,
                                    width: 20,
                                    height: 20,
                                    color: AppColors.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      item.label,
                                      style: const TextStyle(
                                        color: AppColors.secondary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.fade,
                                      softWrap: false,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      : Center(
                          child: Image.asset(
                            item.assetPath,
                            width: 20,
                            height: 20,
                            color: AppColors.textLight,
                          ),
                        ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem({required this.assetPath, required this.label});

  final String assetPath;
  final String label;
}
