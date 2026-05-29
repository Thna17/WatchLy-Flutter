import 'package:flutter/material.dart';
import 'package:watchly_app/features/profile/data/profile_repository.dart';
import 'package:watchly_app/features/profile/models/notification_settings_model.dart';
import 'package:watchly_app/features/profile/models/profile_preferences_model.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final ProfileRepository _profileRepository = ProfileRepository();

  var _isSaving = false;

  Future<void> _update(NotificationSettingsModel settings) async {
    setState(() => _isSaving = true);
    try {
      await _profileRepository.updateNotificationSettings(settings);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update notifications.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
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
            child: StreamBuilder<ProfilePreferencesModel>(
              stream: _profileRepository.streamPreferences(),
              builder: (context, snapshot) {
                final preferences = snapshot.data;
                if (preferences == null) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );
                }

                final settings = preferences.notifications;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SettingsHeader(
                        title: 'Notifications',
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Tune signal, not noise. Movie apps lose trust when every alert feels disposable.',
                        style: TextStyle(
                          color: AppColors.textLight,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _NotificationTile(
                        title: 'New releases',
                        subtitle:
                            'Alerts when saved actors, franchises, or genres drop new titles.',
                        value: settings.releases,
                        onChanged: (value) =>
                            _update(settings.copyWith(releases: value)),
                      ),
                      _NotificationTile(
                        title: 'Recommendations',
                        subtitle:
                            'Curated picks based on what you save and annotate.',
                        value: settings.recommendations,
                        onChanged: (value) =>
                            _update(settings.copyWith(recommendations: value)),
                      ),
                      _NotificationTile(
                        title: 'Watchlist reminders',
                        subtitle:
                            'Gentle nudges to revisit saved films with notes.',
                        value: settings.watchlistReminders,
                        onChanged: (value) => _update(
                          settings.copyWith(watchlistReminders: value),
                        ),
                      ),
                      _NotificationTile(
                        title: 'Product news',
                        subtitle:
                            'Feature launches, editorial drops, and platform updates.',
                        value: settings.productNews,
                        onChanged: (value) =>
                            _update(settings.copyWith(productNews: value)),
                      ),
                      if (_isSaving) ...[
                        const SizedBox(height: 18),
                        const Center(
                          child: Text(
                            'Saving...',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.secondary,
            activeTrackColor: const Color(0xFFCCB4FF),
          ),
        ],
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
