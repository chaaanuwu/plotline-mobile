import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:cross_file/cross_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_state.dart';
import 'package:plotline_mobile/common/helpers/auth_helper.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/common/widgets/movie_poster/poster_card.dart';
import 'package:plotline_mobile/common/widgets/review_sheet/review_sheet.dart';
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

    final backgroundColor = context.theme.scaffoldBackgroundColor;

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);

    final textColor = isDark ? Colors.white : Colors.black;

    final secondaryTextColor = isDark
        ? Colors.white.withValues(alpha: 0.55)
        : Colors.black.withValues(alpha: 0.55);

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
          color: backgroundColor.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reviewer header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProfilePage(userId: user.userId),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 22,
                      backgroundImage:
                          user.avatar != null &&
                              user.avatar!.toString().isNotEmpty
                          ? NetworkImage(user.avatar!)
                          : const AssetImage(AppImages.defaultpfp)
                                as ImageProvider,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName.isNotEmpty ? fullName : 'Unknown user',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatDate(reviewData.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: secondaryTextColor,
                          ),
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
                      ),
                      tooltip: 'More options',
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),

            // Movie preview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: SizedBox(
                  height: 154,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (movie.backdropPath != null &&
                          movie.backdropPath.isNotEmpty)
                        Image.network(
                          '${ImageConfig.tmdbBackdropBaseUrl}${movie.backdropPath}',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Image.asset(
                            AppImages.plotlineCover,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Image.asset(AppImages.plotlineCover, fit: BoxFit.cover),

                      // Overlay
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withValues(alpha: 0.25),
                              backgroundColor.withValues(alpha: 0.78),
                              backgroundColor.withValues(alpha: 0.97),
                            ],
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 88,
                              height: 130,
                              child: PosterCard(
                                posterPath:
                                    movie.posterPath == null ||
                                        movie.posterPath.isEmpty
                                    ? AppImages.popcornCup
                                    : '${ImageConfig.tmdbPosterBaseUrl}${movie.posterPath}',
                                height: 130,
                                spacing: 0,
                              ),
                            ),
                            const SizedBox(width: 14),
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
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (releaseYear.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      releaseYear,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withValues(
                                          alpha: 0.75,
                                        ),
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
            ),

            // Review content
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Text(
                reviewData.reviewDescription,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.65,
                  color: textColor.withValues(alpha: 0.87),
                ),
              ),
            ),

            // Divider
            Divider(height: 1, thickness: 1, color: borderColor),

            // Social actions
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: ReviewAction(
                      icon: _isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label: _likeCount == 0 ? 'Like' : '$_likeCount',
                      isActive: _isLiked,
                      activeColor: const Color(0xFFEF476F),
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
        ),
      ),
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
