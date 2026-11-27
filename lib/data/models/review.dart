import 'package:freezed_annotation/freezed_annotation.dart';

part 'review.freezed.dart';
part 'review.g.dart';

@freezed
class Review with _$Review {
  const factory Review({
    required String reviewId,
    required int movieId,
    required String movieTitle,
    String? moviePosterPath,
    required String userId,
    required String userName,
    String? userAvatar,
    required double rating,
    required String comment,
    required String createdAt,
  }) = _Review;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}
