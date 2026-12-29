import 'dart:typed_data';

class ShareReviewEntity {
  final String reviewToLink;
  final Uint8List image;

  ShareReviewEntity({required this.reviewToLink, required this.image});
}
