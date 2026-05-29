import 'dart:async';

import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/app/services/tmdb_api_service.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/shared/models/movie_item.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_top_search_header.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_grid_card.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_load_error.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.repository, this.initialQuery});

  final AuthRepository repository;
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _defaultQuery = '';
  static const _suggestedGenres = ['Adventure', 'Action', 'Comedy', 'Romance'];

  final TmdbApiService _tmdbApiService = const TmdbApiService();
  late final TextEditingController _searchController;
  Timer? _debounce;

  late Future<List<MovieItem>> _searchResultsFuture;
  var _selectedNavIndex = 1;
  String _activeQuery = _defaultQuery;

  @override
  void initState() {
    super.initState();
    _activeQuery = (widget.initialQuery?.trim().isNotEmpty ?? false)
        ? widget.initialQuery!.trim()
        : _defaultQuery;
    _searchController = TextEditingController(text: _activeQuery);
    _searchResultsFuture = _activeQuery.isEmpty
        ? Future.value(const [])
        : _searchMovies(_activeQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<List<MovieItem>> _searchMovies(String query) async {
    final movies = await _tmdbApiService.searchMovies(query: query);
    return movies.map(MovieItem.fromTmdb).take(18).toList();
  }

  void _executeSearch(String query) {
    setState(() {
      _activeQuery = query;
      _searchResultsFuture = _searchMovies(query);
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        setState(() {
          _activeQuery = '';
          _searchResultsFuture = Future.value(const []);
        });
        return;
      }
      _executeSearch(trimmed);
    });
  }

  void _submitSearch([String? rawQuery]) {
    final query = (rawQuery ?? _searchController.text).trim();
    if (query.isEmpty) {
      setState(() {
        _activeQuery = '';
        _searchResultsFuture = Future.value(const []);
      });
      return;
    }

    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _executeSearch(query);
  }

  void _handleBottomNavTap(int index) {
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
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
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTopSearchHeader(
                          searchBar: AppSearchBar(
                            controller: _searchController,
                            hintText: 'Search through 300+ movies online',
                            onChanged: _onSearchChanged,
                            onSubmitted: _submitSearch,
                          ),
                          onNotificationTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.notifications),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          _activeQuery.isEmpty
                              ? 'Search movies'
                              : 'Search results for $_activeQuery',
                          style: TextStyle(
                            color: _activeQuery.isEmpty
                                ? Colors.white
                                : AppColors.accent,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _suggestedGenres.map((genre) {
                            final selected =
                                genre.toLowerCase() ==
                                _activeQuery.toLowerCase();
                            return GestureDetector(
                              onTap: () => _submitSearch(genre),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.accent.withValues(alpha: 0.18)
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.accent
                                        : Colors.white.withValues(alpha: 0.04),
                                  ),
                                ),
                                child: Text(
                                  genre,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : const Color(0xFFD9DCF0),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 28),
                        FutureBuilder<List<MovieItem>>(
                          future: _searchResultsFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 80),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accent,
                                  ),
                                ),
                              );
                            }

                            if (snapshot.hasError) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 80),
                                child: MovieLoadError(
                                  message: 'Failed to load search results',
                                ),
                              );
                            }

                            final movies = snapshot.data ?? [];
                            if (movies.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 80,
                                ),
                                child: MovieLoadError(
                                  message: _activeQuery.isEmpty
                                      ? 'Search for a movie to see results'
                                      : 'No movies found for this search',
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
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 22,
                                    childAspectRatio: 0.47,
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
