import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/auth/presentation/widgets/brand_mark.dart';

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
  static const _background = Color(0xFF030014);
  static const _surface = Color(0xFF0F0D23);
  static const _surfaceSoft = Color(0xFF17152F);
  static const _textMuted = Color(0xFF9CA4AB);
  static const _textLight = Color(0xFFA8B5DB);
  static const _accent = Color(0xFFAB8BFF);
  static const _secondary = Color(0xFF151312);

  static const _trendingMovies = [
    MovieItem(
      title: 'Gladiator II',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/2cxhvwyEwRlysAmRH4iodkvo0z5.jpg',
    ),
    MovieItem(
      title: 'Mufasa: The Lion King',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/lurEK87kukWNaHd0zYnsi3yzJrs.jpg',
    ),
    MovieItem(
      title: 'Moana 2',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/aLVkiINlIeCkcZIzb7XHzPYgO6L.jpg',
    ),
  ];

  static const _latestMovies = [
    MovieItem(
      title: 'Moana 2',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/aLVkiINlIeCkcZIzb7XHzPYgO6L.jpg',
    ),
    MovieItem(
      title: 'Venom: The Last Dance',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/vGXptEdgZIhPg3cGlc7e8sNPC2e.jpg',
    ),
    MovieItem(
      title: 'Wicked',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/c5Tqxeo1UpBvnAc3csUm7j3hlQl.jpg',
    ),
    MovieItem(
      title: 'Werewolves',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/8rj12tohv1NBZNmpU93f47sAKB8.jpg',
    ),
    MovieItem(
      title: 'Aftermath',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/rk2f7lZ8L8vydmt3gmK6x8OjvCx.jpg',
    ),
    MovieItem(
      title: 'Red One',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/cdxevgS8pJadVvA3BWbD8HfJL3V.jpg',
    ),
    MovieItem(
      title: 'Gladiator II',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/2cxhvwyEwRlysAmRH4iodkvo0z5.jpg',
    ),
    MovieItem(
      title: 'Kraven the Hunter',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/i47IUSsN126K11JUzqQIOi1Mg1M.jpg',
    ),
    MovieItem(
      title: 'Mufasa: The Lion King',
      genreLabel: '2024',
      rating: 4.6,
      imageUrl:
          'https://image.tmdb.org/t/p/w500/lurEK87kukWNaHd0zYnsi3yzJrs.jpg',
    ),
  ];

  var _warningShown = false;
  var _isSigningOut = false;
  var _selectedNavIndex = 0;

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

  Future<void> _handleLogout() async {
    if (_isSigningOut) return;

    setState(() => _isSigningOut = true);

    try {
      await widget.repository.signOut();

      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.authGate, (route) => false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logout failed. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showProfileSheet() async {
    final user = widget.repository.currentUser;
    final displayName = user?.displayName?.trim();
    final email = user?.email?.trim();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 52,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              _ProfileRow(
                iconAssetPath: 'assets/icons/person.png',
                title: displayName == null || displayName.isEmpty
                    ? 'Movie lover'
                    : displayName,
                subtitle: email == null || email.isEmpty ? 'Signed in' : email,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSigningOut ? null : _handleLogout,
                  style: FilledButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: _secondary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: _isSigningOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Image.asset(
                          'assets/icons/person.png',
                          width: 18,
                          height: 18,
                          color: _secondary,
                        ),
                  label: Text(_isSigningOut ? 'Signing out...' : 'Logout'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleBottomNavTap(int index) {
    if (index == 3) {
      _showProfileSheet();
      return;
    }

    setState(() => _selectedNavIndex = index);
    if (index != 0) {
      _showMessage('This tab is a static preview for now.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          const Positioned.fill(child: _BackgroundLayer()),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        const Center(child: BrandMark(width: 48, height: 40)),
                        const SizedBox(height: 20),
                        HomeSearchBar(
                          onTap: () =>
                              _showMessage('Search screen is not built yet.'),
                        ),
                        const SizedBox(height: 34),
                        const SectionTitle(title: 'Trending Movies'),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 262,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _trendingMovies.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 26),
                            itemBuilder: (context, index) {
                              return TrendingMovieCard(
                                movie: _trendingMovies[index],
                                index: index,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        const SectionTitle(title: 'Latest Movies'),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _latestMovies.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 14,
                                childAspectRatio: 0.54,
                              ),
                          itemBuilder: (context, index) {
                            return LatestMovieCard(movie: _latestMovies[index]);
                          },
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
                  child: HomeBottomNavBar(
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

class MovieItem {
  const MovieItem({
    required this.title,
    required this.genreLabel,
    required this.rating,
    required this.imageUrl,
  });

  final String title;
  final String genreLabel;
  final double rating;
  final String imageUrl;
}

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          decoration: BoxDecoration(
            color: _HomeScreenState._surface,
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Image.asset(
                'assets/icons/search.png',
                width: 20,
                height: 20,
                color: _HomeScreenState._accent,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Search for a movie',
                  style: TextStyle(
                    color: _HomeScreenState._textLight,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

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
                  left: -20,
                  bottom: 6,
                  child: SizedBox(
                    width: 54,
                    height: 54,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          'assets/images/rankingGradient.png',
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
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

class LatestMovieCard extends StatelessWidget {
  const LatestMovieCard({super.key, required this.movie});

  final MovieItem movie;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MoviePoster(
            imageUrl: movie.imageUrl,
            width: double.infinity,
            height: double.infinity,
            borderRadius: 12,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          movie.title,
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
              movie.rating.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              movie.genreLabel,
              style: const TextStyle(
                color: _HomeScreenState._textMuted,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            const Text(
              'Movie',
              style: TextStyle(
                color: _HomeScreenState._textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MoviePoster extends StatelessWidget {
  const MoviePoster({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  final String imageUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const _PosterPlaceholder();
          },
          errorBuilder: (context, error, stackTrace) {
            return const _PosterPlaceholder();
          },
        ),
      ),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _HomeScreenState._surfaceSoft,
      child: Center(
        child: Image.asset(
          'assets/icons/play.png',
          width: 24,
          height: 24,
          color: _HomeScreenState._textLight,
        ),
      ),
    );
  }
}

class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      _NavItem(assetPath: 'assets/icons/home.png', label: 'Home'),
      _NavItem(assetPath: 'assets/icons/search.png', label: 'Search'),
      _NavItem(assetPath: 'assets/icons/save.png', label: 'Save'),
      _NavItem(assetPath: 'assets/icons/person.png', label: 'Profile'),
    ];

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: _HomeScreenState._surface,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: _HomeScreenState._surface),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final focused = selectedIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: const EdgeInsets.only(top: 4),
                child: focused
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/highlight.png',
                              fit: BoxFit.fill,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  item.assetPath,
                                  width: 20,
                                  height: 20,
                                  color: _HomeScreenState._secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.label,
                                  style: const TextStyle(
                                    color: _HomeScreenState._secondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : Center(
                        child: Image.asset(
                          item.assetPath,
                          width: 20,
                          height: 20,
                          color: _HomeScreenState._textLight,
                        ),
                      ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.assetPath, required this.label});

  final String assetPath;
  final String label;
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.iconAssetPath,
    required this.title,
    required this.subtitle,
  });

  final String iconAssetPath;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _HomeScreenState._surfaceSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Image.asset(
                iconAssetPath,
                width: 18,
                height: 18,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _HomeScreenState._textMuted,
                    fontSize: 13,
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

class _BackgroundLayer extends StatelessWidget {
  const _BackgroundLayer();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/bg.png',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.topCenter,
    );
  }
}
