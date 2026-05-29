import 'package:flutter/material.dart';
import 'package:watchly_app/features/profile/data/profile_repository.dart';
import 'package:watchly_app/features/profile/models/app_theme_preference.dart';
import 'package:watchly_app/features/profile/models/profile_preferences_model.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  final ProfileRepository _profileRepository = ProfileRepository();
  var _isSaving = false;

  Future<void> _selectTheme(AppThemePreference theme) async {
    setState(() => _isSaving = true);
    try {
      await _profileRepository.updateTheme(theme);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${theme.label} selected.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to update theme.')));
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

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SettingsHeader(
                        title: 'Theme',
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Pick the visual direction you want the product to grow into. This setting is persisted now and positioned for broader app theming later.',
                        style: TextStyle(
                          color: AppColors.textLight,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ...AppThemePreference.values.map((theme) {
                        return _ThemeChoiceCard(
                          theme: theme,
                          selected: preferences.theme == theme,
                          onTap: _isSaving ? null : () => _selectTheme(theme),
                        );
                      }),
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

class _ThemeChoiceCard extends StatelessWidget {
  const _ThemeChoiceCard({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final AppThemePreference theme;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = switch (theme) {
      AppThemePreference.obsidian => const [
        Color(0xFF090315),
        Color(0xFF28155A),
        Color(0xFFCCB4FF),
      ],
      AppThemePreference.moonlight => const [
        Color(0xFF111827),
        Color(0xFF244D7B),
        Color(0xFFA8E0FF),
      ],
      AppThemePreference.ember => const [
        Color(0xFF1A0C12),
        Color(0xFF7E2B2C),
        Color(0xFFFFC48C),
      ],
    };

    final description = switch (theme) {
      AppThemePreference.obsidian => 'The current cinematic purple system.',
      AppThemePreference.moonlight => 'Cooler, quieter, editorial night tones.',
      AppThemePreference.ember =>
        'Warmer, bolder contrast with festival energy.',
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? const Color(0xFFCCB4FF)
                : Colors.white.withValues(alpha: 0.05),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: palette,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    theme.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? const Color(0xFFCCB4FF) : AppColors.textMuted,
            ),
          ],
        ),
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
