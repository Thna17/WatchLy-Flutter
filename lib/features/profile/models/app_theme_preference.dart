enum AppThemePreference {
  obsidian('Obsidian'),
  moonlight('Moonlight'),
  ember('Ember');

  const AppThemePreference(this.label);

  final String label;

  static AppThemePreference fromStorage(String? raw) {
    return AppThemePreference.values.firstWhere(
      (item) => item.name == raw,
      orElse: () => AppThemePreference.obsidian,
    );
  }
}
