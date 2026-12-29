import 'dart:typed_data';
import 'package:plotline_mobile/features/reviews/domain/entity/share_review_entity.dart';

class ShareReviewModel extends ShareReviewEntity {
  ShareReviewModel({required super.reviewToLink, required super.image});

  factory ShareReviewModel.fromResponse({
    required Uint8List image,
    required String reviewToLink,
  }) {
    return ShareReviewModel(reviewToLink: reviewToLink, image: image);
  }
}
