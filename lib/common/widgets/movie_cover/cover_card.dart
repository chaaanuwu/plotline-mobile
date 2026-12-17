import 'package:flutter/material.dart';

class CoverCard extends StatelessWidget {
  final String cover;
  final double height;
  final double width;

  const CoverCard({
    super.key,
    required this.cover,
    required this.height,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.network(cover, fit: BoxFit.cover),
    );
  }
}
