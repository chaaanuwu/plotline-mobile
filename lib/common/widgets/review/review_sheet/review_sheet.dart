import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/common/widgets/button/basic_app_button.dart';

class ReviewSheet extends StatefulWidget {
  final String movieTitle;
  final ValueChanged<String> onSubmit;
  final String? initialReview;

  const ReviewSheet({
    super.key,
    required this.movieTitle,
    required this.onSubmit,
    this.initialReview,
  });

  static Future<void> show({
    required BuildContext context,
    required String movieTitle,
    required ValueChanged<String> onSubmit,
    String? initialReview,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.isDarkMode
          ? const Color(0xFF181818)
          : Colors.white,
      builder: (_) => ReviewSheet(
        movieTitle: movieTitle,
        onSubmit: onSubmit,
        initialReview: initialReview,
      ),
    );
  }

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.initialReview ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    return _controller.text.trim().isNotEmpty;
  }

  bool get _isEditing => widget.initialReview != null;

  void _submit() {
    final review = _controller.text.trim();

    if (!_canSubmit) return;

    widget.onSubmit(review);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final textColor = isDark ? Colors.white : Colors.black87;
    final mutedColor = isDark ? Colors.white60 : Colors.black54;

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    final accentColor = context.theme.colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit your review' : 'Write a review',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              widget.movieTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),

            const SizedBox(height: 24),

            Text(
              'Your thoughts',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: _controller,
              minLines: 4,
              maxLines: 6,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'What did you think of the movie?',
                hintStyle: TextStyle(fontSize: 13, color: mutedColor),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.045)
                    : Colors.black.withValues(alpha: 0.025),
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: accentColor, width: 1.2),
                ),
              ),
            ),

            const SizedBox(height: 12),

            BasicAppButton(
              title: Text(_isEditing ? 'Update Review' : 'Post Review'),
              height: 64,
              backgroundColor: accentColor,
              onPressed: _canSubmit ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}
