// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReviewImpl _$$ReviewImplFromJson(Map<String, dynamic> json) => _$ReviewImpl(
  reviewId: json['reviewId'] as String,
  movieId: (json['movieId'] as num).toInt(),
  movieTitle: json['movieTitle'] as String,
  moviePosterPath: json['moviePosterPath'] as String?,
  userId: json['userId'] as String,
  userName: json['userName'] as String,
  userAvatar: json['userAvatar'] as String?,
  rating: (json['rating'] as num).toDouble(),
  comment: json['comment'] as String,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$$ReviewImplToJson(_$ReviewImpl instance) =>
    <String, dynamic>{
      'reviewId': instance.reviewId,
      'movieId': instance.movieId,
      'movieTitle': instance.movieTitle,
      'moviePosterPath': instance.moviePosterPath,
      'userId': instance.userId,
      'userName': instance.userName,
      'userAvatar': instance.userAvatar,
      'rating': instance.rating,
      'comment': instance.comment,
      'createdAt': instance.createdAt,
    };
