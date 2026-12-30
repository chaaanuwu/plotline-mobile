import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_state.dart';
import 'package:plotline_mobile/common/helpers/auth_helper.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/common/widgets/movie_poster/poster_card.dart';
import 'package:plotline_mobile/common/widgets/review/review_sheet/review_sheet.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_comment_bottom_sheet.dart';
import 'package:plotline_mobile/core/configs/assets/app_images.dart';
import 'package:plotline_mobile/core/configs/urls/image_config.dart';
import 'package:plotline_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/share_review_entity.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/genre_chip.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_action.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_options.dart';
import 'package:plotline_mobile/service_locator.dart';

class ReviewItem extends StatefulWidget {
  final dynamic reviewData;

  const ReviewItem({super.key, required this.reviewData});

  @override
  State<ReviewItem> createState() => ReviewItemState();
}

class ReviewItemState extends State<ReviewItem> {
  String? currentUserId;
  bool _isLiked = false;
  int _likeCount = 0;
  final int _commentCount = 0;

  static const Color _accent = Color(0xFFF59E0B);
  static const Color _likeColor = Color(0xFFEF476F);

  @override
  void initState() {
    super.initState();
    _initializeReview();
  }

  Future<void> _initializeReview() async {
    final userId = await AuthHelper.getUserId();

    currentUserId = userId;

    if (!mounted) return;

    setState(() {
      _likeCount = widget.reviewData.likedBy.length;
      _isLiked = userId != null && widget.reviewData.likedBy.contains(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reviewData = widget.reviewData;
    final user = reviewData.user;
    final movie = reviewData.movie;

    final isDark = context.isDarkMode;

    final cardColor = isDark ? const Color(0xFF151515) : Colors.white;

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.07);

    final textColor = isDark ? Colors.white : const Color(0xFF191919);

    final secondaryTextColor = isDark
        ? Colors.white.withValues(alpha: 0.52)
        : Colors.black.withValues(alpha: 0.48);

    final releaseDate = movie.releaseDate;
    final releaseYear = releaseDate.isNotEmpty
        ? releaseDate.split('-').first
        : '';

    final fullName = [user.firstName, user.lastName]
        .where((name) => name != null && name.toString().trim().isNotEmpty)
        .join(' ');

    return BlocListener<ReviewCubit, ReviewState>(
      listenWhen: (previous, current) {
        if (current is ReviewShareSuccess) {
          return current.reviewId == widget.reviewData.reviewId;
        }

        if (current is ReviewShareFailure) {
          return current.reviewId == widget.reviewData.reviewId;
        }

        return false;
      },
      listener: (context, state) {
        if (state is ReviewShareSuccess) {
          _openShareSheet(state.shareReview);
        } else if (state is ReviewShareFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.035),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reviewer header
              _buildReviewerHeader(
                user: user,
                fullName: fullName,
                textColor: textColor,
                secondaryTextColor: secondaryTextColor,
              ),

              // Cinematic movie preview
              _buildMoviePreview(movie: movie, releaseYear: releaseYear),

              // Review content
              _buildReviewContent(
                reviewData: reviewData,
                textColor: textColor,
                secondaryTextColor: secondaryTextColor,
              ),

              // Social actions
              _buildSocialActions(borderColor: borderColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewerHeader({
    required dynamic user,
    required String fullName,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    final avatar = user.avatar != null && user.avatar!.toString().isNotEmpty
        ? NetworkImage(user.avatar!)
        : const AssetImage(AppImages.defaultpfp) as ImageProvider;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(userId: user.userId),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _accent.withValues(alpha: 0.65),
                  width: 1.3,
                ),
              ),
              child: CircleAvatar(radius: 21, backgroundImage: avatar),
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName.isNotEmpty ? fullName : 'Unknown user',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: secondaryTextColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(widget.reviewData.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (currentUserId == user.userId)
            IconButton(
              onPressed: () => _showOptions(context),
              icon: Icon(
                Icons.more_horiz_rounded,
                color: secondaryTextColor,
                size: 23,
              ),
              tooltip: 'More options',
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }

  Widget _buildMoviePreview({
    required dynamic movie,
    required String releaseYear,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: SizedBox(
          height: 168,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Backdrop
              if (movie.backdropPath != null && movie.backdropPath.isNotEmpty)
                Image.network(
                  '${ImageConfig.tmdbBackdropBaseUrl}${movie.backdropPath}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Image.asset(AppImages.plotlineCover, fit: BoxFit.cover),
                )
              else
                Image.asset(AppImages.plotlineCover, fit: BoxFit.cover),

              // Cinematic overlay
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.76),
                      Colors.black.withValues(alpha: 0.94),
                    ],
                    stops: const [0.0, 0.48, 1.0],
                  ),
                ),
              ),

              // Bottom shadow
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.18),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    // Movie poster
                    Container(
                      width: 91,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: PosterCard(
                          posterPath:
                              movie.posterPath == null ||
                                  movie.posterPath.isEmpty
                              ? AppImages.popcornCup
                              : '${ImageConfig.tmdbPosterBaseUrl}${movie.posterPath}',
                          height: 140,
                          spacing: 0,
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    // Movie information
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.45,
                            ),
                          ),

                          if (releaseYear.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(
                              releaseYear,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],

                          if (movie.genres.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 5,
                              runSpacing: 5,
                              children: movie.genres
                                  .take(3)
                                  .map<Widget>(
                                    (genre) => GenreChip(label: genre),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewContent({
    required dynamic reviewData,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 19, 17, 18),
      child: _ExpandableReviewText(
        text: reviewData.reviewDescription,
        textColor: textColor.withValues(alpha: 0.88),
        secondaryTextColor: secondaryTextColor,
      ),
    );
  }

  Widget _buildSocialActions({required Color borderColor}) {
    return Column(
      children: [
        Divider(height: 1, thickness: 1, color: borderColor),

        Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
          child: Row(
            children: [
              Expanded(
                child: ReviewAction(
                  icon: _isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: _likeCount == 0 ? 'Like' : '$_likeCount',
                  isActive: _isLiked,
                  activeColor: _likeColor,
                  onTap: () async {
                    final wasLiked = _isLiked;

                    setState(() {
                      _isLiked = !wasLiked;
                      _likeCount += wasLiked ? -1 : 1;
                    });

                    await context.read<ReviewCubit>().toggleReviewLike(
                      widget.reviewData.reviewId,
                    );
                  },
                ),
              ),

              Expanded(
                child: ReviewAction(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: _commentCount == 0 ? 'Comment' : '$_commentCount',
                  onTap: () => _showCommentSheet(context),
                ),
              ),

              Expanded(
                child: ReviewAction(
                  icon: LucideIcons.share,
                  label: 'Share',
                  onTap: _shareReview,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return '';

    final DateTime? date = value is DateTime
        ? value.toLocal()
        : DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return value.toString();

    final difference = DateTime.now().difference(date);

    if (difference.isNegative) {
      return DateFormat('MMM dd, yyyy').format(date);
    }

    if (difference.inSeconds < 60) return 'Just now';

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()}w ago';
    }

    return DateFormat('MMM dd, yyyy').format(date);
  }

  void _showOptions(BuildContext context) {
    ReviewOptionsSheet.show(
      context: context,
      onEdit: () {
        ReviewSheet.show(
          context: context,
          movieTitle: widget.reviewData.movie.title,
          initialReview: widget.reviewData.reviewDescription,
          onSubmit: (updatedReview) {
            context.read<ReviewCubit>().editReview(
              widget.reviewData.movie.movieId,
              updatedReview,
            );
          },
        );
      },
      onDelete: () async {
        final confirmed = await _showDeleteConfirmation(context);

        if (!confirmed || !context.mounted) return;

        context.read<ReviewCubit>().deleteReview(
          widget.reviewData.movie.movieId,
        );
      },
    );
  }

  void _showCommentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      enableDrag: false,
      builder: (_) {
        return BlocProvider(
          create: (_) =>
              sl<ReviewCommentsCubit>()
                ..getAllReviewComments(widget.reviewData.reviewId),
          child: ReviewCommentsBottomSheet(
            reviewId: widget.reviewData.reviewId,
          ),
        );
      },
    );
  }

  Future<void> _shareReview() async {
    try {
      await context.read<ReviewCubit>().shareReview(widget.reviewData.reviewId);
    } catch (error) {
      debugPrint('Share review error: $error');
    }
  }

  Future<void> _openShareSheet(ShareReviewEntity shareReview) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              shareReview.image,
              mimeType: 'image/png',
              name: 'plotline-review.png',
            ),
          ],
          fileNameOverrides: ['plotline-review.png'],
          text: shareReview.reviewToLink,
        ),
      );
    } catch (error) {
      debugPrint('Opening share sheet failed: $error');
    }
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    final isDark = context.isDarkMode;

    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      backgroundColor: isDark ? const Color(0xFF181818) : Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.delete_outline_rounded,
                  size: 42,
                  color: Colors.redAccent,
                ),

                const SizedBox(height: 16),

                Text(
                  'Delete review?',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Are you sure you want to delete this review? '
                  'This action cannot be undone.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(sheetContext, false);
                        },
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(sheetContext, true);
                        },
                        child: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }
}

class _ExpandableReviewText extends StatefulWidget {
  final String text;
  final Color textColor;
  final Color secondaryTextColor;

  const _ExpandableReviewText({
    required this.text,
    required this.textColor,
    required this.secondaryTextColor,
  });

  @override
  State<_ExpandableReviewText> createState() => _ExpandableReviewTextState();
}

class _ExpandableReviewTextState extends State<_ExpandableReviewText> {
  bool _expanded = false;
  bool _isOverflowing = false;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.75,
      letterSpacing: 0.05,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Text(
            widget.text,
            maxLines: _expanded ? null : 4,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: textStyle.copyWith(color: widget.textColor),
          ),
        ),

        if (_isOverflowing || _expanded)
          GestureDetector(
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _expanded ? 'See less' : 'See more',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: widget.secondaryTextColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkOverflow();
  }

  @override
  void didUpdateWidget(covariant _ExpandableReviewText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _expanded = false;
      _isOverflowing = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkOverflow();
      });
    }
  }

  void _checkOverflow() {
    final textPainter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.75,
          letterSpacing: 0.05,
        ),
      ),
      maxLines: 4,
      textDirection: Directionality.of(context),
    );

    textPainter.layout(maxWidth: MediaQuery.sizeOf(context).width - 58);

    final overflowing = textPainter.didExceedMaxLines;

    if (_isOverflowing != overflowing && mounted) {
      setState(() {
        _isOverflowing = overflowing;
      });
    }
  }
}
