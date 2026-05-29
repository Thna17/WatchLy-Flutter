import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/auth/presentation/widgets/brand_mark.dart';
import 'package:watchly_app/features/profile/data/profile_repository.dart';
import 'package:watchly_app/features/profile/models/app_theme_preference.dart';
import 'package:watchly_app/features/profile/models/notification_settings_model.dart';
import 'package:watchly_app/features/profile/models/profile_preferences_model.dart';
import 'package:watchly_app/features/profile/models/user_profile_model.dart';
import 'package:watchly_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/watchlist/data/watchlist_repository.dart';
import 'package:watchly_app/features/watchlist/models/watchlist_entry.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileRepository _profileRepository = ProfileRepository();
  final WatchlistRepository _watchlistRepository = WatchlistRepository();

  var _selectedNavIndex = 3;
  var _isSigningOut = false;

  Future<void> _handleLogout() async {
    if (_isSigningOut) return;

    setState(() => _isSigningOut = true);
    try {
      await widget.repository.signOut();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.authGate, (route) => false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logout failed. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  void _handleBottomNavTap(int index) {
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      return;
    }
    if (index == 1) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.search);
      return;
    }
    if (index == 2) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.watchlist);
      return;
    }
    setState(() => _selectedNavIndex = index);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackgroundLayer()),
          SafeArea(
            child: StreamBuilder<UserProfileModel>(
              stream: _profileRepository.streamProfile(),
              builder: (context, profileSnapshot) {
                final profile =
                    profileSnapshot.data ??
                    const UserProfileModel(
                      uid: '',
                      fullName: 'Movie lover',
                      email: '',
                      username: '@watchly',
                      bio: '',
                      photoUrl: '',
                      photoPublicId: '',
                      photoDeleteToken: '',
                      photoUploadedAtMillis: 0,
                    );

                return StreamBuilder<ProfilePreferencesModel>(
                  stream: _profileRepository.streamPreferences(),
                  builder: (context, preferencesSnapshot) {
                    final preferences =
                        preferencesSnapshot.data ??
                        ProfilePreferencesModel(
                          theme: _fallbackTheme(),
                          notifications: _fallbackNotifications(),
                        );

                    return StreamBuilder<List<WatchlistEntry>>(
                      stream: _watchlistRepository.streamEntries(),
                      builder: (context, watchlistSnapshot) {
                        final entries =
                            watchlistSnapshot.data ?? const <WatchlistEntry>[];
                        final savedCount = entries.length;
                        final watchedCount = entries
                            .where((entry) => entry.isWatched)
                            .length;
                        final favoriteCount = entries
                            .where((entry) => entry.isFavorite)
                            .length;

                        return Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  14,
                                  20,
                                  24,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Center(
                                      child: BrandMark(width: 100, height: 70),
                                    ),
                                    const SizedBox(height: 26),
                                    Row(
                                      children: [
                                        ProfileAvatar(profile: profile),
                                        const SizedBox(width: 18),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                profile.fullName,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 21,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                profile.username,
                                                style: const TextStyle(
                                                  color: AppColors.textLight,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              if (profile.bio
                                                  .trim()
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 10),
                                                Text(
                                                  profile.bio,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: AppColors.textMuted,
                                                    fontSize: 13.5,
                                                    height: 1.5,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 28),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _ProfileMetric(
                                            value: '$watchedCount',
                                            label: 'WATCHED',
                                          ),
                                        ),
                                        Container(
                                          width: 1,
                                          height: 48,
                                          color: Colors.white.withValues(
                                            alpha: 0.10,
                                          ),
                                        ),
                                        Expanded(
                                          child: _ProfileMetric(
                                            value: '$favoriteCount',
                                            label: 'FAVORITES',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 28),
                                    Center(
                                      child: FilledButton(
                                        onPressed: () => Navigator.of(
                                          context,
                                        ).pushNamed(AppRoutes.accountSettings),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFCCB4FF,
                                          ),
                                          foregroundColor: AppColors.secondary,
                                          minimumSize: const Size(132, 48),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'Edit Profile',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 36),
                                    _SettingsTile(
                                      icon: Icons.person_outline_rounded,
                                      title: 'Account',
                                      onTap: () => Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.accountSettings),
                                    ),
                                    _SettingsTile(
                                      icon: Icons.notifications_none_rounded,
                                      title: 'Notifications',
                                      onTap: () => Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.notifications),
                                    ),
                                    _SettingsTile(
                                      icon: Icons.bookmark_outline_rounded,
                                      title: 'Watchlist',
                                      trailingText: '$savedCount saved',
                                      onTap: () => Navigator.of(context)
                                          .pushReplacementNamed(
                                            AppRoutes.watchlist,
                                          ),
                                    ),
                                    _SettingsTile(
                                      icon: Icons.help_outline_rounded,
                                      title: 'Support',
                                      trailingText: 'Soon',
                                      onTap: () => _showMessage(
                                        'Support center is not built yet.',
                                      ),
                                    ),
                                    _SettingsTile(
                                      icon: Icons.logout_rounded,
                                      title: _isSigningOut
                                          ? 'Logging out...'
                                          : 'Logout',
                                      destructive: true,
                                      onTap: _isSigningOut
                                          ? null
                                          : _handleLogout,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
                              child: AppBottomNavBar(
                                selectedIndex: _selectedNavIndex,
                                onTap: _handleBottomNavTap,
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  AppThemePreference _fallbackTheme() => AppThemePreference.obsidian;

  NotificationSettingsModel _fallbackNotifications() {
    return const NotificationSettingsModel(
      releases: true,
      recommendations: true,
      watchlistReminders: true,
      productNews: false,
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final titleColor = destructive ? const Color(0xFFE5A1A6) : Colors.white;
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 6,
          ),
          onTap: onTap,
          leading: Icon(icon, color: titleColor),
          title: Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailingText != null)
                Text(
                  trailingText!,
                  style: const TextStyle(
                    color: Color(0xFFD2B2FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: destructive
                    ? const Color(0xFFE5A1A6)
                    : AppColors.textMuted,
              ),
            ],
          ),
        ),
        Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
      ],
    );
  }
}
