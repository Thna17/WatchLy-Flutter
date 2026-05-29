import 'package:flutter/material.dart';
import 'package:watchly_app/app/config/api_constants.dart';
import 'package:watchly_app/app/models/movie_details_model.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/app/services/tmdb_api_service.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_load_error.dart';
import 'package:watchly_app/features/trailer/presentation/screens/trailer_player_screen.dart';
import 'package:watchly_app/features/watchlist/data/watchlist_repository.dart';
import 'package:watchly_app/features/watchlist/models/watchlist_entry.dart';
import 'package:watchly_app/features/watchlist/presentation/screens/add_note_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({super.key, required this.movieId});

  final int movieId;

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  final TmdbApiService _tmdbApiService = const TmdbApiService();
  final WatchlistRepository _watchlistRepository = WatchlistRepository();

  late Future<MovieDetailsModel> _movieDetailsFuture;
  WatchlistEntry? _watchlistEntry;
  var _isWatchlistLoading = true;
  var _isTrailerLoading = false;
  var _isTrackingSaving = false;

  @override
  void initState() {
    super.initState();
    _movieDetailsFuture = _tmdbApiService.getMovieDetails(widget.movieId);
    _loadWatchlistEntry();
  }

  Future<void> _loadWatchlistEntry() async {
    try {
      final entry = await _watchlistRepository.getEntry(widget.movieId);
      if (!mounted) return;

      setState(() {
        _watchlistEntry = entry;
        _isWatchlistLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isWatchlistLoading = false);
      _showMessage('Could not load watchlist state for this movie.');
    }
  }

  void _returnHome() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  WatchlistEntry _baseEntryForMovie(MovieDetailsModel movie) {
    return _watchlistEntry ?? WatchlistEntry.fromMovieDetails(movie);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openAddNote(MovieDetailsModel movie) async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.addNote,
      arguments: AddNoteScreenArgs(
        entry: _baseEntryForMovie(movie),
        isExistingEntry: _watchlistEntry != null,
      ),
    );

    if (result != true) return;

    await _loadWatchlistEntry();
    if (!mounted) return;

    if (_watchlistEntry == null) {
      _showMessage('Removed from watchlist.');
      return;
    }

    _showMessage(
      _watchlistEntry!.hasNote
          ? 'Watchlist note saved.'
          : 'Added to watchlist without a note.',
    );
  }

  Future<void> _updateTracking(
    MovieDetailsModel movie, {
    bool? isFavorite,
    bool? isWatched,
    double? userRating,
    bool userRatingChanged = false,
  }) async {
    if (_isTrackingSaving) return;

    final hadExistingEntry = _watchlistEntry != null;
    final baseEntry = _baseEntryForMovie(movie);
    final updatedEntry = baseEntry.copyWith(
      isFavorite: isFavorite,
      isWatched: isWatched,
      userRating: userRating,
      userRatingChanged: userRatingChanged,
    );

    setState(() {
      _isTrackingSaving = true;
      _watchlistEntry = updatedEntry;
    });

    try {
      await _watchlistRepository.saveEntry(updatedEntry);
      if (!mounted) return;
      _showMessage(
        hadExistingEntry ? 'Tracking updated.' : 'Added to watchlist.',
      );
      await _loadWatchlistEntry();
    } catch (_) {
      if (!mounted) return;
      setState(() => _watchlistEntry = baseEntry);
      _showMessage('Could not update your tracking right now.');
    } finally {
      if (mounted) {
        setState(() => _isTrackingSaving = false);
      }
    }
  }

  Future<void> _watchTrailer(MovieDetailsModel movie) async {
    if (_isTrailerLoading) return;

    setState(() => _isTrailerLoading = true);
    try {
      final trailer = await _tmdbApiService.getMovieTrailer(movie.id);
      if (!mounted) return;

      if (trailer == null) {
        _showMessage('No trailer is available for this movie yet.');
        return;
      }

      final posterUrl = movie.posterPath.isNotEmpty
          ? '${ApiConstants.tmdbImageBaseUrl}${movie.posterPath}'
          : movie.backdropPath.isNotEmpty
          ? '${ApiConstants.tmdbImageBaseUrl}${movie.backdropPath}'
          : '';

      await Navigator.of(context).pushNamed(
        AppRoutes.trailerPlayer,
        arguments: TrailerPlayerScreenArgs(
          movieTitle: movie.title,
          posterUrl: posterUrl,
          overview: movie.overview,
          trailer: trailer,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Failed to load trailer. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isTrailerLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<MovieDetailsModel>(
        future: _movieDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }

          if (snapshot.hasError) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        color: Colors.white,
                      ),
                    ),
                    const Expanded(
                      child: MovieLoadError(
                        message: 'Failed to load movie details',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final movie = snapshot.data!;
          final heroImageUrl = movie.backdropPath.isNotEmpty
              ? '${ApiConstants.tmdbImageBaseUrl}${movie.backdropPath}'
              : movie.posterPath.isNotEmpty
              ? '${ApiConstants.tmdbImageBaseUrl}${movie.posterPath}'
              : '';

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _DetailsHero(
                  title: movie.title,
                  imageUrl: heroImageUrl,
                  onBackPressed: () => Navigator.of(context).maybePop(),
                  onPlayPressed: () => _watchTrailer(movie),
                  isTrailerLoading: _isTrailerLoading,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _buildMetaLine(movie),
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          _StatPill(
                            icon: Icons.star_rounded,
                            label:
                                '${movie.voteAverage.toStringAsFixed(1)}/10 (${_ratingVotes(movie.voteAverage)})',
                            highlight: true,
                          ),
                          const SizedBox(width: 12),
                          _StatPill(
                            icon: Icons.trending_up_rounded,
                            label:
                                '${movie.runtime > 0 ? movie.runtime ~/ 60 : 1}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _PersonalTrackingCard(
                        entry: _baseEntryForMovie(movie),
                        isSaving: _isTrackingSaving || _isWatchlistLoading,
                        onFavoriteToggle: () => _updateTracking(
                          movie,
                          isFavorite: !_baseEntryForMovie(movie).isFavorite,
                        ),
                        onWatchedToggle: () => _updateTracking(
                          movie,
                          isWatched: !_baseEntryForMovie(movie).isWatched,
                        ),
                        onRatingSelected: (value) => _updateTracking(
                          movie,
                          userRating: value,
                          userRatingChanged: true,
                        ),
                        onClearRating: () => _updateTracking(
                          movie,
                          userRating: null,
                          userRatingChanged: true,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const _SectionLabel('Overview'),
                      const SizedBox(height: 8),
                      Text(
                        movie.overview.isEmpty
                            ? 'No overview available for this movie yet.'
                            : movie.overview,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _InfoBlock(
                              label: 'Release date',
                              value: _formatReleaseDate(movie.releaseDate),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _InfoBlock(
                              label: 'Status',
                              value: movie.status.isEmpty
                                  ? 'Unknown'
                                  : movie.status,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const _SectionLabel('Genres'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: movie.genres.isEmpty
                            ? const [_FallbackChip(label: 'Unknown')]
                            : movie.genres
                                  .map((genre) => _FallbackChip(label: genre))
                                  .toList(),
                      ),
                      const SizedBox(height: 22),
                      _InfoBlock(
                        label: 'Countries',
                        value: movie.productionCountries.isEmpty
                            ? 'Unknown'
                            : movie.productionCountries.join('  •  '),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _InfoBlock(
                              label: 'Budget',
                              value: _formatMoney(movie.budget),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _InfoBlock(
                              label: 'Revenue',
                              value: _formatMoney(movie.revenue),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _InfoBlock(
                        label: 'Tagline',
                        value: movie.tagline.isEmpty
                            ? 'No tagline available'
                            : movie.tagline,
                      ),
                      const SizedBox(height: 22),
                      _InfoBlock(
                        label: 'Production Companies',
                        value: movie.productionCompanies.isEmpty
                            ? 'Unknown'
                            : movie.productionCompanies.join('  •  '),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: _returnHome,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFCCB4FF),
                                foregroundColor: AppColors.secondary,
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Return Home',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isWatchlistLoading
                                  ? null
                                  : () => _openAddNote(movie),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color(0xFFCDC6F6),
                                ),
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: _isWatchlistLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      _watchlistEntry != null
                                          ? Icons.edit_note_rounded
                                          : Icons.bookmark_border_rounded,
                                    ),
                              label: Text(
                                _watchlistEntry != null
                                    ? 'Notes & Rating'
                                    : 'Add to Watchlist',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _buildMetaLine(MovieDetailsModel movie) {
    final parts = <String>[];
    if (movie.releaseDate.length >= 4) {
      parts.add(movie.releaseDate.substring(0, 4));
    }
    if (movie.certification.isNotEmpty) {
      parts.add(movie.certification);
    }
    if (movie.runtime > 0) {
      parts.add(_formatRuntime(movie.runtime));
    }
    return parts.join('  •  ');
  }

  String _formatRuntime(int runtimeMinutes) {
    if (runtimeMinutes <= 0) return 'N/A';
    final hours = runtimeMinutes ~/ 60;
    final minutes = runtimeMinutes % 60;
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes}m';
  }

  String _formatReleaseDate(String rawDate) {
    if (rawDate.isEmpty) return 'Unknown';
    final date = DateTime.tryParse(rawDate);
    if (date == null) return rawDate;
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatMoney(int amount) {
    if (amount <= 0) return 'Unknown';
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return '\$$buffer';
  }

  String _ratingVotes(double voteAverage) {
    final estimatedVotes = (voteAverage * 20).round();
    return '${estimatedVotes}K';
  }
}

class _PersonalTrackingCard extends StatelessWidget {
  const _PersonalTrackingCard({
    required this.entry,
    required this.isSaving,
    required this.onFavoriteToggle,
    required this.onWatchedToggle,
    required this.onRatingSelected,
    required this.onClearRating,
  });

  final WatchlistEntry entry;
  final bool isSaving;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onWatchedToggle;
  final ValueChanged<double> onRatingSelected;
  final VoidCallback onClearRating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your tracking',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isSaving)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Save your own opinion here. This is separate from TMDB and lives in your personal Firestore profile.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TrackingActionChip(
                  label: entry.isFavorite ? 'Favorite' : 'Mark Favorite',
                  icon: entry.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  selected: entry.isFavorite,
                  selectedColor: const Color(0xFFFF7FA1),
                  onTap: isSaving ? null : onFavoriteToggle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TrackingActionChip(
                  label: entry.isWatched ? 'Watched' : 'Mark Watched',
                  icon: entry.isWatched
                      ? Icons.visibility_rounded
                      : Icons.visibility_outlined,
                  selected: entry.isWatched,
                  selectedColor: const Color(0xFF8CE0C4),
                  onTap: isSaving ? null : onWatchedToggle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Your rating',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: isSaving || !entry.hasUserRating ? null : onClearRating,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textLight,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('Clear'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(5, (index) {
              final value = (index + 1).toDouble();
              final selected = (entry.userRating ?? 0) >= value;
              return InkWell(
                onTap: isSaving ? null : () => onRatingSelected(value),
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF2C2754)
                        : Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFFE0C45A)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 17,
                        color: selected
                            ? const Color(0xFFF5C84B)
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$value',
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.textLight,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TrackingActionChip extends StatelessWidget {
  const _TrackingActionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? selectedColor.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? selectedColor.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? selectedColor : AppColors.textLight,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsHero extends StatelessWidget {
  const _DetailsHero({
    required this.title,
    required this.imageUrl,
    required this.onBackPressed,
    required this.onPlayPressed,
    required this.isTrailerLoading,
  });

  final String title;
  final String imageUrl;
  final VoidCallback onBackPressed;
  final VoidCallback onPlayPressed;
  final bool isTrailerLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _HeroFallback(title: title);
              },
            )
          else
            _HeroFallback(title: title),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.18),
                  Colors.black.withValues(alpha: 0.1),
                  AppColors.background.withValues(alpha: 0.92),
                  AppColors.background,
                ],
                stops: const [0, 0.36, 0.82, 1],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: IconButton.filled(
                  onPressed: onBackPressed,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.3),
                  ),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: GestureDetector(
                onTap: isTrailerLoading ? null : onPlayPressed,
                child: Container(
                  width: 94,
                  height: 94,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.38),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isTrailerLoading
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Container(
                            width: 74,
                            height: 74,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD0B6FF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Color(0xFF171028),
                              size: 38,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.only(top: 126),
              child: Text(
                'Watch Trailer',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceSoft,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.textLight,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(label),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFE7E2FF),
            fontSize: 15,
            height: 1.6,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FallbackChip extends StatelessWidget {
  const _FallbackChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF2C2754) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: highlight ? const Color(0xFFF5C84B) : AppColors.textLight,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFDAD2FF),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
