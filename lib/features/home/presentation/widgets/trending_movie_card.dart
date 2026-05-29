import 'package:flutter/material.dart';
import 'package:watchly_app/features/shared/models/movie_item.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_poster.dart';

class TrendingMovieCard extends StatelessWidget {
  const TrendingMovieCard({
    super.key,
    required this.movie,
    required this.index,
  });

  final MovieItem movie;
  final int index;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      child: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                MoviePoster(
                  imageUrl: movie.imageUrl,
                  width: 128,
                  height: 184,
                  borderRadius: 16,
                ),
                Positioned(
                  left: -10,
                  bottom: 6,
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFD6C7FF),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
