import 'package:flutter/material.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/trailer/models/movie_trailer_model.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class TrailerPlayerScreenArgs {
  const TrailerPlayerScreenArgs({
    required this.movieTitle,
    required this.posterUrl,
    required this.overview,
    required this.trailer,
  });

  final String movieTitle;
  final String posterUrl;
  final String overview;
  final MovieTrailerModel trailer;
}

class TrailerPlayerScreen extends StatefulWidget {
  const TrailerPlayerScreen({super.key, required this.args});

  final TrailerPlayerScreenArgs args;

  @override
  State<TrailerPlayerScreen> createState() => _TrailerPlayerScreenState();
}

class _TrailerPlayerScreenState extends State<TrailerPlayerScreen> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.args.trailer.key,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        interfaceLanguage: 'en',
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackgroundLayer()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'Watch Trailer',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: YoutubePlayer(
                      controller: _controller,
                      backgroundColor: AppColors.surface,
                      aspectRatio: 16 / 9,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.args.movieTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.args.trailer.name,
                          style: const TextStyle(
                            color: Color(0xFFD7C3FF),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _TrailerTag(
                              label: widget.args.trailer.official
                                  ? 'Official'
                                  : 'Fan Upload',
                            ),
                            const SizedBox(width: 10),
                            _TrailerTag(label: widget.args.trailer.type),
                            const SizedBox(width: 10),
                            const _TrailerTag(label: 'YouTube'),
                          ],
                        ),
                        if (widget.args.overview.trim().isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            widget.args.overview,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 14,
                              height: 1.65,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailerTag extends StatelessWidget {
  const _TrailerTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
