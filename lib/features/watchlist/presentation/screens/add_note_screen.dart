import 'package:flutter/material.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';
import 'package:watchly_app/features/shared/presentation/widgets/movie_poster.dart';
import 'package:watchly_app/features/watchlist/data/watchlist_repository.dart';
import 'package:watchly_app/features/watchlist/models/watchlist_entry.dart';

class AddNoteScreenArgs {
  const AddNoteScreenArgs({required this.entry, required this.isExistingEntry});

  final WatchlistEntry entry;
  final bool isExistingEntry;
}

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key, required this.args});

  final AddNoteScreenArgs args;

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final WatchlistRepository _watchlistRepository = WatchlistRepository();
  late final TextEditingController _noteController;
  late double? _userRating;
  late bool _isFavorite;
  late bool _isWatched;

  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.args.entry.note);
    _userRating = widget.args.entry.userRating;
    _isFavorite = widget.args.entry.isFavorite;
    _isWatched = widget.args.entry.isWatched;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save({String? overrideNote}) async {
    if (_isSaving) return;

    setState(() => _isSaving = true);
    try {
      await _watchlistRepository.saveEntry(
        widget.args.entry.copyWith(
          note: overrideNote ?? _noteController.text.trim(),
          isFavorite: _isFavorite,
          isWatched: _isWatched,
          userRating: _userRating,
          userRatingChanged: true,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save note. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteNote() async {
    await _save(overrideNote: '');
  }

  Future<void> _removeFromWatchlist() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);
    try {
      await _watchlistRepository.removeEntry(widget.args.entry.movieId);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to remove this movie from watchlist.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _lastEditedLabel() {
    final updatedAt = widget.args.entry.updatedAt;
    if (updatedAt == null) return 'New note';

    final difference = DateTime.now().difference(updatedAt);
    if (difference.inMinutes < 1) {
      return 'Last edited just now';
    }
    if (difference.inHours < 1) {
      return 'Last edited ${difference.inMinutes}m ago';
    }
    if (difference.inDays < 1) return 'Last edited ${difference.inHours}h ago';
    if (difference.inDays < 7) return 'Last edited ${difference.inDays}d ago';

    final month = _monthName(updatedAt.month);
    return 'Last edited $month ${updatedAt.day}, ${updatedAt.year}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.args.entry;
    final hasInitialNote = entry.note.trim().isNotEmpty;
    final deleteLabel = widget.args.isExistingEntry && hasInitialNote
        ? 'Delete Note'
        : 'Skip Note';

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
                            onPressed: _isSaving
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'Add Note',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MoviePoster(
                          imageUrl: entry.imageUrl,
                          width: 110,
                          height: 152,
                          borderRadius: 16,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Image.asset(
                                      'assets/icons/star.png',
                                      width: 18,
                                      height: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      entry.tmdbRating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${entry.genreLabel} • Movie',
                                  style: const TextStyle(
                                    color: AppColors.textLight,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _noteController,
                          maxLines: 9,
                          minLines: 9,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            height: 1.7,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText:
                                'Why did you save this movie? Add a quick thought, mood, reminder, or rewatch reason.',
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 15,
                              height: 1.6,
                            ),
                          ),
                        ),
                        Divider(
                          color: Colors.white.withValues(alpha: 0.08),
                          height: 24,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _lastEditedLabel(),
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _noteController,
                              builder: (context, value, _) {
                                return Text(
                                  '${value.text.characters.length} characters',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your rating',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(5, (index) {
                            final value = (index + 1).toDouble();
                            final selected = (_userRating ?? 0) >= value;
                            return GestureDetector(
                              onTap: () => setState(() => _userRating = value),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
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
                                      size: 18,
                                      color: selected
                                          ? const Color(0xFFF5C84B)
                                          : AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$value',
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : AppColors.textLight,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => setState(() => _userRating = null),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textLight,
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text('Clear rating'),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Private to your account. This is your own score, separate from the TMDB community rating.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _TrackingToggleCard(
                          icon: Icons.favorite_rounded,
                          title: 'Favorite',
                          subtitle: 'Pin this title to your top picks',
                          selected: _isFavorite,
                          onTap: () =>
                              setState(() => _isFavorite = !_isFavorite),
                          selectedColor: const Color(0xFFFF7FA1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TrackingToggleCard(
                          icon: Icons.visibility_rounded,
                          title: 'Watched',
                          subtitle: 'Mark it as completed',
                          selected: _isWatched,
                          onTap: () => setState(() => _isWatched = !_isWatched),
                          selectedColor: const Color(0xFF8CE0C4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : _save,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFCCB4FF),
                            foregroundColor: AppColors.secondary,
                            minimumSize: const Size.fromHeight(54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_rounded, size: 18),
                          label: const Text(
                            'Save',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isSaving
                              ? null
                              : widget.args.isExistingEntry && hasInitialNote
                              ? _deleteNote
                              : () => _save(overrideNote: ''),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFFFC0CB),
                            side: const BorderSide(color: Color(0x66FFFFFF)),
                            minimumSize: const Size.fromHeight(54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: Icon(
                            widget.args.isExistingEntry && hasInitialNote
                                ? Icons.delete_outline_rounded
                                : Icons.fast_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            deleteLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.args.isExistingEntry) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: _isSaving ? null : _removeFromWatchlist,
                        child: const Text(
                          'Remove from watchlist',
                          style: TextStyle(
                            color: Color(0xFFFFA7A7),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingToggleCard extends StatelessWidget {
  const _TrackingToggleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? selectedColor.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? selectedColor.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: selected ? selectedColor : AppColors.textLight),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
