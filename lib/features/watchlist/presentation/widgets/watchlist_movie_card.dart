import 'package:flutter/material.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_poster.dart';
import 'package:watchly_app/features/watchlist/models/watchlist_entry.dart';

class WatchlistMovieCard extends StatelessWidget {
  const WatchlistMovieCard({super.key, required this.entry});

  final WatchlistEntry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: MoviePoster(
                  imageUrl: entry.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 12,
                ),
              ),
              if (entry.hasNote)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.44),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sticky_note_2_rounded,
                          size: 13,
                          color: Color(0xFFD8C4FF),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Note',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned(
                left: 8,
                top: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entry.isFavorite)
                      _CardBadge(
                        icon: Icons.favorite_rounded,
                        label: 'Favorite',
                        color: const Color(0xFFFF7FA1),
                      ),
                    if (entry.isFavorite && entry.isWatched)
                      const SizedBox(height: 6),
                    if (entry.isWatched)
                      _CardBadge(
                        icon: Icons.visibility_rounded,
                        label: 'Watched',
                        color: const Color(0xFF8CE0C4),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          entry.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Image.asset('assets/icons/star.png', width: 14, height: 14),
            const SizedBox(width: 4),
            Text(
              entry.tmdbRating.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (entry.hasUserRating) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.star_half_rounded,
                size: 14,
                color: Color(0xFFD7C05B),
              ),
              const SizedBox(width: 4),
              Text(
                'You ${entry.userRating!.toStringAsFixed(1)}',
                style: const TextStyle(
                  color: Color(0xFFDAD2FF),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                '${entry.genreLabel} • Movie',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          entry.hasNote ? entry.note : 'Tap to add a note',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: entry.hasNote
                ? const Color(0xFFD8DCF2)
                : AppColors.textMuted,
            fontSize: 11.5,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _CardBadge extends StatelessWidget {
  const _CardBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
