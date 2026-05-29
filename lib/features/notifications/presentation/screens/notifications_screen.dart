import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/notifications/data/notification_repository.dart';
import 'package:watchly_app/features/notifications/models/app_notification.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';

enum _NotificationFilter { all, unread }

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationRepository _notificationRepository =
      NotificationRepository();

  _NotificationFilter _filter = _NotificationFilter.all;
  var _isMarkingAllRead = false;

  Future<void> _markAllAsRead() async {
    if (_isMarkingAllRead) return;

    setState(() => _isMarkingAllRead = true);
    try {
      await _notificationRepository.markAllAsRead();
    } finally {
      if (mounted) {
        setState(() => _isMarkingAllRead = false);
      }
    }
  }

  Future<void> _openNotification(AppNotification notification) async {
    if (notification.isUnread) {
      await _notificationRepository.markAsRead(notification.id);
    }
    if (!mounted) return;

    if (notification.targetRoute == AppRoutes.movieDetails) {
      final movieId = notification.targetMovieId;
      if (movieId != null) {
        await Navigator.of(
          context,
        ).pushNamed(AppRoutes.movieDetails, arguments: movieId);
      }
      return;
    }

    if (notification.targetRoute == AppRoutes.watchlist ||
        notification.targetRoute == AppRoutes.profile ||
        notification.targetRoute == AppRoutes.accountSettings ||
        notification.targetRoute == AppRoutes.notificationSettings) {
      await Navigator.of(context).pushNamed(notification.targetRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackgroundLayer()),
          SafeArea(
            child: StreamBuilder<List<AppNotification>>(
              stream: _notificationRepository.streamNotifications(),
              builder: (context, snapshot) {
                final notifications =
                    snapshot.data ?? const <AppNotification>[];
                final unreadCount = notifications
                    .where((item) => item.isUnread)
                    .length;
                final visibleNotifications = _filter == _NotificationFilter.all
                    ? notifications
                    : notifications.where((item) => item.isUnread).toList();

                return Column(
                  children: [
                    _NotificationsHeader(
                      unreadCount: unreadCount,
                      isMarkingAllRead: _isMarkingAllRead,
                      onBack: () => Navigator.of(context).maybePop(),
                      onOpenSettings: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.notificationSettings),
                      onMarkAllRead: unreadCount == 0 ? null : _markAllAsRead,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'A real notification center should feel calm, ranked, and actionable instead of noisy. This one surfaces account signals, watchlist updates, and recommendation cues in a single feed.',
                              style: TextStyle(
                                color: AppColors.textLight,
                                fontSize: 14,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                _FilterChip(
                                  label: 'All',
                                  selected: _filter == _NotificationFilter.all,
                                  onTap: () => setState(
                                    () => _filter = _NotificationFilter.all,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _FilterChip(
                                  label: 'Unread',
                                  selected:
                                      _filter == _NotificationFilter.unread,
                                  badgeCount: unreadCount,
                                  onTap: () => setState(
                                    () => _filter = _NotificationFilter.unread,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            if (snapshot.connectionState ==
                                ConnectionState.waiting)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 120),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accent,
                                  ),
                                ),
                              )
                            else if (visibleNotifications.isEmpty)
                              _NotificationsEmptyState(
                                filter: _filter,
                                onOpenSettings: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.notificationSettings),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: visibleNotifications.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final notification =
                                      visibleNotifications[index];
                                  return _NotificationCard(
                                    notification: notification,
                                    onTap: () =>
                                        _openNotification(notification),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsHeader extends StatelessWidget {
  const _NotificationsHeader({
    required this.unreadCount,
    required this.isMarkingAllRead,
    required this.onBack,
    required this.onOpenSettings,
    required this.onMarkAllRead,
  });

  final int unreadCount;
  final bool isMarkingAllRead;
  final VoidCallback onBack;
  final VoidCallback onOpenSettings;
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onOpenSettings,
                        icon: const Icon(Icons.tune_rounded),
                        color: Colors.white,
                      ),
                      TextButton(
                        onPressed: onMarkAllRead,
                        child: Text(
                          isMarkingAllRead ? 'Marking...' : 'Read all',
                          style: TextStyle(
                            color: onMarkAllRead == null
                                ? AppColors.textMuted
                                : const Color(0xFFD8BEFF),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF2DE7F0), Color(0xFFAB8BFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Color(0xFF091018),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notification Center',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        unreadCount == 0
                            ? 'All caught up. New signals will land here as your account and watchlist change.'
                            : '$unreadCount unread ${unreadCount == 1 ? 'update' : 'updates'} waiting.',
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.accent.withValues(alpha: 0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.accent
                  : Colors.white.withValues(alpha: 0.05),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if ((badgeCount ?? 0) > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.16)
                        : const Color(0xFFFF4B4B),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${badgeCount! > 9 ? '9+' : badgeCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = _typeAccent(notification.type);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: notification.isUnread
                ? const Color(0xFF17142C)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: notification.isUnread
                  ? accent.withValues(alpha: 0.35)
                  : Colors.white.withValues(alpha: 0.05),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _NotificationVisual(notification: notification, accent: accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _timeAgo(notification.createdAt),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification.body,
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 13.5,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (notification.isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        if (notification.isUnread) const SizedBox(width: 8),
                        Text(
                          notification.isUnread ? 'Unread' : 'Opened',
                          style: TextStyle(
                            color: notification.isUnread
                                ? Colors.white
                                : AppColors.textMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _typeAccent(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.account:
        return const Color(0xFF2DE7F0);
      case AppNotificationType.watchlist:
        return const Color(0xFFFFC61A);
      case AppNotificationType.recommendation:
        return const Color(0xFFAB8BFF);
      case AppNotificationType.product:
        return const Color(0xFF16DAE5);
      case AppNotificationType.release:
        return const Color(0xFFE885FF);
    }
  }

  String _timeAgo(DateTime? createdAt) {
    if (createdAt == null) return 'Now';
    final difference = DateTime.now().difference(createdAt);
    if (difference.inMinutes < 1) return 'Now';
    if (difference.inHours < 1) return '${difference.inMinutes}m';
    if (difference.inDays < 1) return '${difference.inHours}h';
    if (difference.inDays < 7) return '${difference.inDays}d';
    return '${createdAt.month}/${createdAt.day}';
  }
}

class _NotificationVisual extends StatelessWidget {
  const _NotificationVisual({required this.notification, required this.accent});

  final AppNotification notification;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (notification.imageUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.network(
          notification.imageUrl,
          width: 70,
          height: 92,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: 70,
      height: 92,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [accent.withValues(alpha: 0.95), const Color(0xFF17142C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        _iconForType(notification.type),
        color: Colors.white,
        size: 30,
      ),
    );
  }

  IconData _iconForType(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.account:
        return Icons.person_outline_rounded;
      case AppNotificationType.watchlist:
        return Icons.bookmark_rounded;
      case AppNotificationType.recommendation:
        return Icons.auto_awesome_rounded;
      case AppNotificationType.product:
        return Icons.bolt_rounded;
      case AppNotificationType.release:
        return Icons.theaters_rounded;
    }
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState({
    required this.filter,
    required this.onOpenSettings,
  });

  final _NotificationFilter filter;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final isUnreadView = filter == _NotificationFilter.unread;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFAB8BFF).withValues(alpha: 0.85),
                  const Color(0xFF2DE7F0).withValues(alpha: 0.85),
                ],
              ),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF091018),
              size: 36,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isUnreadView
                ? 'No unread notifications'
                : 'Notification feed is quiet',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isUnreadView
                ? 'Everything important has already been opened. New activity will show up here as it happens.'
                : 'As you save titles, write notes, and shape your taste profile, Watchly will build a clean history of updates here.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onOpenSettings,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Open notification settings'),
          ),
        ],
      ),
    );
  }
}
