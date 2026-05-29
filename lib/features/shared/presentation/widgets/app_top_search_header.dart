import 'package:flutter/material.dart';
import 'package:watchly_app/features/auth/presentation/widgets/brand_mark.dart';

import 'app_notification_button.dart';

class AppTopSearchHeader extends StatelessWidget {
  const AppTopSearchHeader({
    super.key,
    required this.searchBar,
    this.onNotificationTap,
  });

  final Widget searchBar;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 60),
        const Center(child: BrandMark(width: 150, height: 100)),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: searchBar),
            const SizedBox(width: 14),
            AppNotificationButton(onTap: onNotificationTap),
          ],
        ),
      ],
    );
  }
}
