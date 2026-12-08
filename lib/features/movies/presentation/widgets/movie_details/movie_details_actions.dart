import 'package:flutter/material.dart';
import 'package:flutter_modern_animated_loader/flutter_animated_loader.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:plotline_mobile/common/helpers/app_snackbar.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/common/widgets/button/basic_app_button.dart';
import 'package:plotline_mobile/common/widgets/review_sheet/review_sheet.dart';
import 'package:plotline_mobile/core/configs/theme/app_colors.dart';

class MovieDetailsActions extends StatelessWidget {
  final String movieTitle;
  final VoidCallback? onMarkWatched;
  final VoidCallback? onToggleWatchlist;
  final ValueChanged<String>? onWriteReview;
  final bool releasedStatus;

  // History
  final bool isInHistory;
  final bool isHistoryLoading;

  // Watchlist
  final bool isInWatchlist;
  final bool isWatchlistLoading;

  const MovieDetailsActions({
    super.key,
    this.onMarkWatched,
    this.onToggleWatchlist,
    this.onWriteReview,
    this.isInHistory = false,
    this.isHistoryLoading = true,
    this.isInWatchlist = false,
    this.isWatchlistLoading = true,
    required this.movieTitle,
    required this.releasedStatus,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = context.theme.colorScheme.primary;
    final secondaryColor = context.theme.colorScheme.secondary;

    return Column(
      children: [
        Row(
          children: [
            // Mark as Watched
            Expanded(
              flex: 3,
              child: Tooltip(
                message: isHistoryLoading
                    ? 'Checking history...'
                    : isInHistory
                    ? 'Already Watched'
                    : 'Mark as Watched',
                child: BasicAppButton(
                  onPressed: !releasedStatus
                      ? null
                      : () {
                          if (isHistoryLoading) return;
                          onMarkWatched?.call();
                        },
                  height: 52,
                  backgroundColor: isInHistory ? secondaryColor : primaryColor,
                  textColor: Colors.white,
                  title: isHistoryLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: FlutterAnimatedLoader.staggerWave(
                            color: Colors.white,
                            size: 28,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.circleCheckBig, size: 22),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                isInHistory ? 'Watched' : 'Mark as Watched',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Watchlist
            Expanded(
              flex: 1,
              child: Tooltip(
                message: isWatchlistLoading
                    ? 'Checking watchlist...'
                    : isInWatchlist
                    ? 'Remove from Watchlist'
                    : 'Add to Watchlist',
                child: BasicAppButton(
                  onPressed: () {
                    if (isWatchlistLoading) return;
                    onToggleWatchlist?.call();
                  },
                  height: 52,
                  backgroundColor: AppColors.accentColor.withValues(
                    alpha: 0.15,
                  ),
                  textColor: isInWatchlist
                      ? Colors.white
                      : AppColors.accentColor,
                  borderColor: AppColors.accentColor.withValues(alpha: 1.0),
                  title: isWatchlistLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: FlutterAnimatedLoader.staggerWave(
                            color: AppColors.accentColor,
                            size: 28,
                          ),
                        )
                      : Icon(
                          isInWatchlist ? Icons.bookmark : LucideIcons.bookmark,
                          size: 23,
                          color: AppColors.accentColor,
                        ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Write a Review
        SizedBox(
          width: double.infinity,
          child: BasicAppButton(
            onPressed: () {
              if (!isInHistory) {
                AppSnackBar.showInfo(
                  context,
                  'You must mark the movie as watched first.',
                );
                return;
              } else {
                ReviewSheet.show(
                  context: context,
                  movieTitle: movieTitle,
                  showRating: false,
                  onRatingChanged: (rating) {
                    // Handle rating
                  },
                  onSubmit: (review) {
                    onWriteReview?.call(review);
                  },
                );
              }
            },
            height: 52,
            backgroundColor: secondaryColor.withValues(alpha: 0.15),
            textColor: secondaryColor,
            borderColor: secondaryColor.withValues(alpha: 0.4),
            title: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.messagesSquare, size: 22),
                SizedBox(width: 8),
                Text(
                  'Write a Review',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
