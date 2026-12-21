import 'package:flutter/material.dart';
import 'package:plotline_mobile/features/profile/presentation/pages/profile_page.dart';

class ReviewCommentAvatar extends StatelessWidget {
  final String userId;
  final String imageUrl;
  final String name;
  final double radius;
  final Color backgroundColor;
  final Color textColor;

  const ReviewCommentAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.backgroundColor,
    required this.textColor,
    this.radius = 19,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProfilePage(userId: userId)),
          );
        },
        child: ClipOval(
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _buildFallback(initial),
                )
              : _buildFallback(initial),
        ),
      ),
    );
  }

  Widget _buildFallback(String initial) {
    return Center(
      child: Text(
        initial,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      ),
    );
  }
}
