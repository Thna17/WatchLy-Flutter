import 'package:flutter/material.dart';
import 'package:watchly_app/features/notifications/data/notification_repository.dart';

import 'app_colors.dart';

class AppNotificationButton extends StatelessWidget {
  AppNotificationButton({super.key, this.onTap})
    : _notificationRepository = NotificationRepository();

  final VoidCallback? onTap;
  final NotificationRepository _notificationRepository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _notificationRepository.streamUnreadCount(),
      builder: (context, snapshot) {
        final unreadCount = snapshot.data ?? 0;
        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Center(
                  child: Icon(
                    Icons.notifications_rounded,
                    color: Color(0xFFFFC61A),
                    size: 28,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: 0,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4B4B),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.background,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
