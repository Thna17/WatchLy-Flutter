import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/app/services/tmdb_api_service.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/home/presentation/widgets/section_title.dart';
import 'package:watchly_app/features/home/presentation/widgets/trending_movie_card.dart';
import 'package:watchly_app/features/notifications/data/notification_repository.dart';
import 'package:watchly_app/features/shared/models/movie_item.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_top_search_header.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_grid_card.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_load_error.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    this.showProfileWarning = false,
  });

  final AuthRepository repository;
  final bool showProfileWarning;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TmdbApiService _tmdbApiService = const TmdbApiService();
  final NotificationRepository _notificationRepository =
      NotificationRepository();

  late Future<List<MovieItem>> _trendingMoviesFuture;
  late Future<List<MovieItem>> _latestMoviesFuture;

  var _warningShown = false;
  var _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _notificationRepository.ensureDefaultNotifications();

    _trendingMoviesFuture = _tmdbApiService.getTrendingMovies().then(
      (movies) => movies.map(MovieItem.fromTmdb).take(10).toList(),
    );

    _latestMoviesFuture = _tmdbApiService.getPopularMovies().then(
      (movies) => movies.map(MovieItem.fromTmdb).take(18).toList(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (widget.showProfileWarning && !_warningShown) {
      _warningShown = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your account was created, but the Firestore profile was not saved.',
            ),
          ),
        );
      });
    }
  }

  Future<void> _refreshMovies() async {
    setState(() {
      _trendingMoviesFuture = _tmdbApiService.getTrendingMovies().then(
        (movies) => movies.map(MovieItem.fromTmdb).take(10).toList(),
      );

      _latestMoviesFuture = _tmdbApiService.getPopularMovies().then(
        (movies) => movies.map(MovieItem.fromTmdb).take(18).toList(),
      );
    });
  }

  void _handleBottomNavTap(int index) {
    if (index == 1) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.search);
      return;
    }

    if (index == 3) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.profile);
      return;
    }

    setState(() => _selectedNavIndex = index);

    if (index == 2) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.watchlist);
    }
  }

  void _handleMovieTap(MovieItem movie) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.movieDetails, arguments: movie.id);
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
                  child: RefreshIndicator(
                    onRefresh: _refreshMovies,
                    color: AppColors.accent,
                    backgroundColor: AppColors.surface,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTopSearchHeader(
                            searchBar: AppSearchBar(
                              onTap: () => Navigator.of(
                                context,
                              ).pushReplacementNamed(AppRoutes.search),
                            ),
                            onNotificationTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.notifications),
                          ),
                          const SizedBox(height: 34),
                          const SectionTitle(title: 'Trending Movies'),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 262,
                            child: FutureBuilder<List<MovieItem>>(
                              future: _trendingMoviesFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (snapshot.hasError) {
                                  return const MovieLoadError(
                                    message: 'Failed to load trending movies',
                                  );
                                }

                                final movies = snapshot.data ?? [];

                                if (movies.isEmpty) {
                                  return const MovieLoadError(
                                    message: 'No trending movies found',
                                  );
                                }

                                return ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: movies.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(width: 26),
                                  itemBuilder: (context, index) {
                                    final movie = movies[index];

                                    return GestureDetector(
                                      onTap: () => _handleMovieTap(movie),
                                      child: TrendingMovieCard(
                                        movie: movie,
                                        index: index,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          const SectionTitle(title: 'Latest Movies'),
                          const SizedBox(height: 12),
                          FutureBuilder<List<MovieItem>>(
                            future: _latestMoviesFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              if (snapshot.hasError) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40),
                                  child: MovieLoadError(
                                    message: 'Failed to load latest movies',
                                  ),
                                );
                              }

                              final movies = snapshot.data ?? [];

                              if (movies.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40),
                                  child: MovieLoadError(
                                    message: 'No latest movies found',
                                  ),
                                );
                              }

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: movies.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 20,
                                      mainAxisSpacing: 14,
                                      childAspectRatio: 0.54,
                                    ),
                                itemBuilder: (context, index) {
                                  final movie = movies[index];

                                  return GestureDetector(
                                    onTap: () => _handleMovieTap(movie),
                                    child: MovieGridCard(movie: movie),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 90),
                        ],
                      ),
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
            ),
          ),
        ],
      ),
    );
  }
}
