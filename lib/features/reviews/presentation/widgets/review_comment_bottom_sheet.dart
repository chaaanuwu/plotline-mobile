import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_state.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_comment_item.dart';

class ReviewCommentsBottomSheet extends StatelessWidget {
  final String reviewId;

  const ReviewCommentsBottomSheet({super.key, required this.reviewId});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final textColor = isDark ? Colors.white : Colors.black;
    final subtitleColor = isDark ? Colors.white60 : Colors.black54;
    final primaryColor = context.theme.colorScheme.primary;

    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : Colors.white;
    final cardColor = isDark ? const Color(0xFF171717) : Colors.grey.shade100;
    final inputColor = isDark ? const Color(0xFF242424) : Colors.grey.shade100;

    return DraggableScrollableSheet(
      initialChildSize: 1,
      minChildSize: 0.5,
      maxChildSize: 1,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: BlocBuilder<ReviewCommentsCubit, ReviewCommentsState>(
                    builder: (context, state) {
                      final comments = state is ReviewCommentsLoaded
                          ? state.reviewComments
                          : <ReviewCommentsEntity>[];

                      final isLoading =
                          state is ReviewCommentsLoading ||
                          state is ReviewCommentsInitial;

                      final isError = state is ReviewCommentsError;

                      return ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        itemCount: comments.isNotEmpty
                            ? comments.length + 1
                            : 2,
                        separatorBuilder: (_, _) => const SizedBox(height: 22),
                        itemBuilder: (context, index) {
                          // Draggable handle - part of the scrollable content.
                          if (index == 0) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Container(
                                  width: 38,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: subtitleColor.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            );
                          }

                          if (isLoading) {
                            return SizedBox(
                              height: 250,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: primaryColor,
                                ),
                              ),
                            );
                          }

                          if (isError) {
                            return SizedBox(
                              height: 250,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      color: subtitleColor,
                                      size: 36,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Failed to load comments',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextButton(
                                      onPressed: () {
                                        context
                                            .read<ReviewCommentsCubit>()
                                            .getAllReviewComments(reviewId);
                                      },
                                      child: Text(
                                        'Try again',
                                        style: TextStyle(color: primaryColor),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          if (comments.isEmpty) {
                            return SizedBox(
                              height: 250,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.mode_comment_outlined,
                                      size: 38,
                                      color: subtitleColor,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No comments yet',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Be the first to share your thoughts.',
                                      style: TextStyle(
                                        color: subtitleColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return ReviewCommentItem(
                            comment: comments[index - 1],
                            textColor: textColor,
                            subtitleColor: subtitleColor,
                            cardColor: cardColor,
                          );
                        },
                      );
                    },
                  ),
                ),

                _CommentInput(
                  reviewId: reviewId,
                  textColor: textColor,
                  subtitleColor: subtitleColor,
                  backgroundColor: backgroundColor,
                  inputColor: inputColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CommentInput extends StatefulWidget {
  final String reviewId;
  final Color textColor;
  final Color subtitleColor;
  final Color backgroundColor;
  final Color inputColor;

  const _CommentInput({
    required this.textColor,
    required this.subtitleColor,
    required this.backgroundColor,
    required this.inputColor,
    required this.reviewId,
  });

  @override
  State<_CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<_CommentInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        border: Border(
          top: BorderSide(color: widget.subtitleColor.withValues(alpha: 0.15)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: context.theme.colorScheme.secondary,
              child: Icon(Icons.person_rounded, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(color: widget.textColor, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Write a comment...',
                  hintStyle: TextStyle(
                    color: widget.subtitleColor,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: widget.inputColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                final comment = _controller.text.trim();

                if (comment.isEmpty) return;

                context.read<ReviewCommentsCubit>().addReviewComment(
                  widget.reviewId,
                  comment,
                );

                _controller.clear();
                _focusNode.unfocus();
              },
              icon: Icon(
                Icons.send_rounded,
                color: context.theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
