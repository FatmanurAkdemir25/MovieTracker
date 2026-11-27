import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:movie_tracker/core/constants/app_colors.dart';
import 'package:movie_tracker/core/utils/validators.dart';
import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/data/models/review.dart';

class RatingDialog extends StatefulWidget {
  final Movie movie;
  final String userId;
  final String userName;
  final Function(Review review) onSubmit;

  const RatingDialog({
    super.key,
    required this.movie,
    required this.userId,
    required this.userName,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    required Movie movie,
    required String userId,
    required String userName,
    required Function(Review review) onSubmit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RatingDialog(
        movie: movie,
        userId: userId,
        userName: userName,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  double _rating = 4.0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final review = Review(
        reviewId: '${widget.movie.id}_${widget.userId}',
        movieId: widget.movie.id,
        movieTitle: widget.movie.title,
        moviePosterPath: widget.movie.posterPath,
        userId: widget.userId,
        userName: widget.userName,
        rating: _rating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );

      widget.onSubmit(review);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: bottomInset + 20,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'İnceleme Yaz',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                widget.movie.title,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: Column(
                  children: [
                    RatingBar.builder(
                      initialRating: _rating,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      itemCount: 5,
                      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                      itemBuilder: (context, _) => const Icon(
                        Icons.star_rounded,
                        color: AppColors.starActive,
                      ),
                      onRatingUpdate: (rating) {
                        setState(() {
                          _rating = rating;
                        });
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Puanınız: ${_rating.toStringAsFixed(1)} / 5.0',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _commentController,
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(
                  hintText: 'Bu film hakkında ne düşünüyorsunuz? (En az 10 karakter)',
                  alignLabelWithHint: true,
                ),
                validator: Validators.validateReview,
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _submit,
                child: const Text('İncelemeyi Yayınla'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
