import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_state.dart';

class ReviewCommentsBottomSheet extends StatelessWidget {
  final String reviewId;

  const ReviewCommentsBottomSheet({super.key, required this.reviewId});

  String _formatTime(String dateString) {
    final date = DateTime.tryParse(dateString)?.toLocal();

    if (date == null) return '';

    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildAvatar({
    required String imageUrl,
    required String name,
    required Color cardColor,
    required Color textColor,
  }) {
    return CircleAvatar(
      radius: 19,
      backgroundColor: cardColor,
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            : Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildComment({
    required ReviewCommentsEntity comment,
    required Color textColor,
    required Color subtitleColor,
    required Color cardColor,
  }) {
    final user = comment.userEntity;
    final fullName = '${user.firstName} ${user.lastName}'.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAvatar(
          imageUrl: user.avatar,
          name: fullName,
          cardColor: cardColor,
          textColor: textColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? 'Unknown User' : fullName,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      comment.comment,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _formatTime(comment.createdAt.toString()),
                style: TextStyle(color: subtitleColor, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({
    required Color textColor,
    required Color subtitleColor,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.mode_comment_outlined, size: 38, color: subtitleColor),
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
            style: TextStyle(color: subtitleColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsList({
    required List<ReviewCommentsEntity> comments,
    required Color textColor,
    required Color subtitleColor,
    required Color cardColor,
  }) {
    if (comments.isEmpty) {
      return _buildEmptyState(
        textColor: textColor,
        subtitleColor: subtitleColor,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: comments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 22),
      itemBuilder: (context, index) {
        return _buildComment(
          comment: comments[index],
          textColor: textColor,
          subtitleColor: subtitleColor,
          cardColor: cardColor,
        );
      },
    );
  }

  Widget _buildCommentInput({
    required Color textColor,
    required Color subtitleColor,
    required Color backgroundColor,
    required Color inputColor,
  }) {
    return _CommentInput(
      textColor: textColor,
      subtitleColor: subtitleColor,
      backgroundColor: backgroundColor,
      inputColor: inputColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final textColor = isDark ? Colors.white : Colors.black;
    final subtitleColor = isDark ? Colors.white60 : Colors.black54;

    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : Colors.white;

    final cardColor = isDark ? const Color(0xFF171717) : Colors.grey.shade100;

    final inputColor = isDark ? const Color(0xFF242424) : Colors.grey.shade100;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height,
        child: ColoredBox(
          color: backgroundColor,
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ReviewCommentsCubit, ReviewCommentsState>(
                  builder: (context, state) {
                    if (state is ReviewCommentsLoading ||
                        state is ReviewCommentsInitial) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFF59E0B),
                        ),
                      );
                    }

                    if (state is ReviewCommentsError) {
                      return Center(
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
                              style: TextStyle(color: textColor, fontSize: 14),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                context
                                    .read<ReviewCommentsCubit>()
                                    .getAllReviewComments(reviewId);
                              },
                              child: const Text(
                                'Try again',
                                style: TextStyle(color: Color(0xFFF59E0B)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is ReviewCommentsLoaded) {
                      return _buildCommentsList(
                        comments: state.reviewComments,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        cardColor: cardColor,
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
              _buildCommentInput(
                textColor: textColor,
                subtitleColor: subtitleColor,
                backgroundColor: backgroundColor,
                inputColor: inputColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentInput extends StatefulWidget {
  final Color textColor;
  final Color subtitleColor;
  final Color backgroundColor;
  final Color inputColor;

  const _CommentInput({
    required this.textColor,
    required this.subtitleColor,
    required this.backgroundColor,
    required this.inputColor,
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
            const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFF6366F1),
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
                // Comment submission will be connected
                // when the add-comment Cubit/use case is implemented.
              },
              icon: const Icon(Icons.send_rounded, color: Color(0xFFF59E0B)),
            ),
          ],
        ),
      ),
    );
  }
}
