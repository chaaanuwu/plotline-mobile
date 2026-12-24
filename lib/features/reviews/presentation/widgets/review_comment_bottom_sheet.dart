import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:plotline_mobile/features/profile/presentation/cubit/profile_state.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_state.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/comment_options_bottom_sheet.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_comment_item.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_comment_item_skeleton.dart';

class ReviewCommentsBottomSheet extends StatefulWidget {
  final String reviewId;

  const ReviewCommentsBottomSheet({super.key, required this.reviewId});

  @override
  State<ReviewCommentsBottomSheet> createState() =>
      _ReviewCommentsBottomSheetState();
}

class _ReviewCommentsBottomSheetState extends State<ReviewCommentsBottomSheet> {
  ReviewCommentsEntity? _editingComment;

  void _showCommentOptions(ReviewCommentsEntity comment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) {
        return CommentOptionsBottomSheet(
          onEdit: () {
            setState(() {
              _editingComment = comment;
            });
          },
          onDelete: () async {
            final shouldDelete = await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  backgroundColor: context.isDarkMode
                      ? const Color(0xFF171717)
                      : Colors.white,
                  title: Text(
                    "Delete comment?",
                    style: TextStyle(
                      color: context.isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  content: Text(
                    "Are you sure you want to delete this comment? This action cannot be undone.",
                    style: TextStyle(
                      color: context.isDarkMode
                          ? Colors.white70
                          : Colors.black54,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                );
              },
            );

            if (shouldDelete == true && mounted) {
              context.read<ReviewCommentsCubit>().deleteReviewComment(
                comment.reviewId,
                comment.commentId,
              );
            }
          },
        );
      },
    );
  }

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
        return AnimatedPadding(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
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
                          itemCount: isLoading
                              ? 4
                              : comments.isNotEmpty
                              ? comments.length + 1
                              : 2,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 22),
                          itemBuilder: (context, index) {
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
                                      color: subtitleColor.withValues(
                                        alpha: 0.4,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              );
                            }

                            if (isLoading) {
                              return ReviewCommentItemSkeleton(
                                subtitleColor: subtitleColor,
                                cardColor: cardColor,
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
                                              .getAllReviewComments(
                                                widget.reviewId,
                                              );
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

                            final comment = comments[index - 1];

                            return GestureDetector(
                              onLongPress: () {
                                _showCommentOptions(comment);
                              },
                              child: ReviewCommentItem(
                                comment: comment,
                                textColor: textColor,
                                subtitleColor: subtitleColor,
                                cardColor: cardColor,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  _CommentInput(
                    key: const ValueKey('comment_input'),
                    reviewId: widget.reviewId,
                    comment: _editingComment,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                    backgroundColor: backgroundColor,
                    inputColor: inputColor,
                    onCancelEdit: () {
                      setState(() {
                        _editingComment = null;
                      });
                    },
                    onSuccess: () {
                      setState(() {
                        _editingComment = null;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CommentInput extends StatefulWidget {
  final String reviewId;
  final ReviewCommentsEntity? comment;

  final Color textColor;
  final Color subtitleColor;
  final Color backgroundColor;
  final Color inputColor;

  final VoidCallback onCancelEdit;
  final VoidCallback onSuccess;

  const _CommentInput({
    super.key,
    required this.reviewId,
    required this.comment,
    required this.textColor,
    required this.subtitleColor,
    required this.backgroundColor,
    required this.inputColor,
    required this.onCancelEdit,
    required this.onSuccess,
  });

  @override
  State<_CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<_CommentInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _setCommentText();
  }

  @override
  void didUpdateWidget(covariant _CommentInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.comment?.commentId != widget.comment?.commentId) {
      _setCommentText();

      if (widget.comment != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _focusNode.requestFocus();
          }
        });
      }
    }
  }

  void _setCommentText() {
    _controller.text = widget.comment?.comment ?? '';

    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  Future<void> _submitComment() async {
    final commentText = _controller.text.trim();

    if (commentText.isEmpty || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final cubit = context.read<ReviewCommentsCubit>();

      if (widget.comment != null) {
        await cubit.editReviewComment(
          widget.reviewId,
          widget.comment!.commentId,
          commentText,
        );
      } else {
        await cubit.addReviewComment(widget.reviewId, commentText);
      }

      if (!mounted) return;

      _controller.clear();
      _focusNode.unfocus();

      widget.onSuccess();
    } catch (error) {
      debugPrint('Submit comment error: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.comment != null;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEditing)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _isSubmitting ? null : widget.onCancelEdit,
                  child: const Text('Cancel editing'),
                ),
              ),
            Row(
              children: [
                BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (context, state) {
                    final user = state is ProfileLoaded
                        ? state.profile.user
                        : null;

                    return CircleAvatar(
                      radius: 20,
                      backgroundColor: context.theme.colorScheme.secondary,
                      backgroundImage: user != null && user.avatarUrl.isNotEmpty
                          ? NetworkImage(user.avatarUrl)
                          : null,
                      child: user == null || user.avatarUrl.isEmpty
                          ? const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 19,
                            )
                          : null,
                    );
                  },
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
                      hintText: isEditing
                          ? 'Edit your comment...'
                          : 'Write a comment...',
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
                  onPressed: _isSubmitting ? null : _submitComment,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.theme.colorScheme.primary,
                          ),
                        )
                      : Icon(
                          isEditing ? Icons.check_rounded : Icons.send_rounded,
                          color: context.theme.colorScheme.primary,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
