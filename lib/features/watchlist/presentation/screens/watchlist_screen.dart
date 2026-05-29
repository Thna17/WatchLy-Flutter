import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_top_search_header.dart';
import 'package:watchly_app/features/watchlist/data/watchlist_repository.dart';
import 'package:watchly_app/features/watchlist/models/watchlist_entry.dart';
import 'package:watchly_app/features/watchlist/presentation/screens/add_note_screen.dart';
import 'package:watchly_app/features/watchlist/presentation/widgets/watchlist_movie_card.dart';

enum _WatchlistSort { recentlyAdded, alphabetical, topRated }

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  final WatchlistRepository _watchlistRepository = WatchlistRepository();

  var _selectedNavIndex = 2;
  String _selectedGenre = 'All Genres';
  _WatchlistSort _selectedSort = _WatchlistSort.recentlyAdded;

  void _handleBottomNavTap(int index) {
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      return;
    }
    if (index == 1) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.search);
      return;
    }
    if (index == 3) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.profile);
      return;
    }
    setState(() => _selectedNavIndex = index);
  }

  Future<void> _openNoteEditor(WatchlistEntry entry) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.addNote,
      arguments: AddNoteScreenArgs(entry: entry, isExistingEntry: true),
    );
  }

  List<WatchlistEntry> _filterAndSort(List<WatchlistEntry> entries) {
    final filtered = _selectedGenre == 'All Genres'
        ? List<WatchlistEntry>.from(entries)
        : entries.where((entry) => entry.genreLabel == _selectedGenre).toList();

    switch (_selectedSort) {
      case _WatchlistSort.alphabetical:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case _WatchlistSort.topRated:
        filtered.sort((a, b) {
          final left = a.userRating ?? a.tmdbRating;
          final right = b.userRating ?? b.tmdbRating;
          return right.compareTo(left);
        });
      case _WatchlistSort.recentlyAdded:
        filtered.sort((a, b) {
          final aTime =
              a.updatedAt ??
              a.createdAt ??
              DateTime.fromMillisecondsSinceEpoch(0);
          final bTime =
              b.updatedAt ??
              b.createdAt ??
              DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackgroundLayer()),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder<List<WatchlistEntry>>(
                    stream: _watchlistRepository.streamEntries(),
                    builder: (context, snapshot) {
                      final entries = snapshot.data ?? const <WatchlistEntry>[];
                      final genres = <String>{
                        'All Genres',
                        ...entries
                            .map((entry) => entry.genreLabel)
                            .where((genre) => genre.isNotEmpty),
                      }.toList();
                      final visibleEntries = _filterAndSort(entries);

                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTopSearchHeader(
                              searchBar: AppSearchBar(
                                hintText: 'Search through 300+ movies online',
                                onTap: () => Navigator.of(
                                  context,
                                ).pushReplacementNamed(AppRoutes.search),
                              ),
                              onNotificationTap: () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.notifications),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Your Watchlist',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${entries.length} ${entries.length == 1 ? 'title' : 'titles'} saved',
                              style: const TextStyle(
                                color: AppColors.textLight,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                _WatchlistMenuChip<String>(
                                  label: _selectedGenre,
                                  icon: Icons.tune_rounded,
                                  items: genres,
                                  onSelected: (value) {
                                    setState(() => _selectedGenre = value);
                                  },
                                ),
                                const SizedBox(width: 12),
                                _WatchlistMenuChip<_WatchlistSort>(
                                  label: _sortLabel(_selectedSort),
                                  icon: Icons.expand_more_rounded,
                                  items: _WatchlistSort.values,
                                  onSelected: (value) {
                                    setState(() => _selectedSort = value);
                                  },
                                  labelBuilder: _sortLabel,
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            if (snapshot.connectionState ==
                                ConnectionState.waiting)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 100),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accent,
                                  ),
                                ),
                              )
                            else if (snapshot.hasError)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.05),
                                  ),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(
                                      Icons.cloud_off_rounded,
                                      color: Color(0xFFD3BDFF),
                                      size: 42,
                                    ),
                                    SizedBox(height: 14),
                                    Text(
                                      'Watchlist unavailable',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'The app could not read your watchlist right now. Check your connection or Firestore rules and try again.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.textLight,
                                        fontSize: 14,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (visibleEntries.isEmpty)
                              _WatchlistEmptyState(
                                hasSavedTitles: entries.isNotEmpty,
                                selectedGenre: _selectedGenre,
                                onBrowseMovies: () => Navigator.of(
                                  context,
                                ).pushReplacementNamed(AppRoutes.search),
                              )
                            else
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: visibleEntries.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 18,
                                      mainAxisSpacing: 22,
                                      childAspectRatio: 0.36,
                                    ),
                                itemBuilder: (context, index) {
                                  final entry = visibleEntries[index];
                                  return GestureDetector(
                                    onTap: () => _openNoteEditor(entry),
                                    child: WatchlistMovieCard(entry: entry),
                                  );
                                },
                              ),
                            const SizedBox(height: 90),
                          ],
                        ),
                      );
                    },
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
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(_WatchlistSort sort) {
    switch (sort) {
      case _WatchlistSort.recentlyAdded:
        return 'Recently Added';
      case _WatchlistSort.alphabetical:
        return 'A-Z';
      case _WatchlistSort.topRated:
        return 'Top Rated';
    }
  }
}

class _WatchlistMenuChip<T> extends StatelessWidget {
  const _WatchlistMenuChip({
    required this.label,
    required this.icon,
    required this.items,
    required this.onSelected,
    this.labelBuilder,
  });

  final String label;
  final IconData icon;
  final List<T> items;
  final ValueChanged<T> onSelected;
  final String Function(T value)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      color: const Color(0xFF17142A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) {
        return items.map((item) {
          final resolvedLabel = labelBuilder != null
              ? labelBuilder!(item)
              : '$item';
          return PopupMenuItem<T>(
            value: item,
            child: Text(
              resolvedLabel,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchlistEmptyState extends StatelessWidget {
  const _WatchlistEmptyState({
    required this.hasSavedTitles,
    required this.selectedGenre,
    required this.onBrowseMovies,
  });

  final bool hasSavedTitles;
  final String selectedGenre;
  final VoidCallback onBrowseMovies;

  @override
  Widget build(BuildContext context) {
    final message = hasSavedTitles
        ? 'No saved titles match $selectedGenre. Switch the filter or edit your notes.'
        : 'Your watchlist is empty. Save a movie and add a note so this page becomes your personal queue.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.bookmark_add_outlined,
            color: Color(0xFFD3BDFF),
            size: 42,
          ),
          const SizedBox(height: 14),
          const Text(
            'Nothing here yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onBrowseMovies,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFCCB4FF),
              foregroundColor: AppColors.secondary,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Browse Movies',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
