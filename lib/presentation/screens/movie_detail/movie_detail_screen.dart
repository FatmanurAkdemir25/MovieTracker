import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movie_tracker/core/constants/api_constants.dart';
import 'package:movie_tracker/core/constants/app_colors.dart';
import 'package:movie_tracker/core/utils/app_formatters.dart';
import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/logic/movies/movie_detail_cubit.dart';
import 'package:movie_tracker/logic/movies/movie_detail_state.dart';
import 'package:movie_tracker/logic/social/watchlist_cubit.dart';
import 'package:movie_tracker/logic/social/review_cubit.dart';
import 'package:movie_tracker/logic/auth/auth_cubit.dart';
import 'package:movie_tracker/logic/auth/auth_state.dart';
import 'package:movie_tracker/presentation/widgets/rating_dialog.dart';
import 'package:movie_tracker/presentation/widgets/error_view.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;
  final Movie? initialMovie;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialMovie,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MovieDetailCubit>().loadMovieDetails(widget.movieId);
    context.read<ReviewCubit>().loadReviews(widget.movieId);
  }

  Future<void> _launchTrailer(String key) async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=$key');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceLightColor = isDark ? AppColors.darkSurfaceLight : AppColors.lightSurfaceLight;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return Scaffold(
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          if (state.status == MovieDetailStatus.loading && state.movieDetail == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          if (state.status == MovieDetailStatus.error && state.movieDetail == null) {
            return Scaffold(
              appBar: AppBar(),
              body: ErrorView(
                message: state.errorMessage ?? 'Film detayları yüklenemedi.',
                onRetry: () => context.read<MovieDetailCubit>().loadMovieDetails(widget.movieId),
              ),
            );
          }

          final detail = state.movieDetail;
          final title = detail?.title ?? widget.initialMovie?.title ?? 'Film Detayı';
          final backdrop = detail?.backdropPath ?? widget.initialMovie?.backdropPath;
          final backdropUrl = backdrop != null ? '${ApiConstants.originalImageBaseUrl}$backdrop' : null;
          final posterUrl = detail?.posterPath != null ? '${ApiConstants.imageBaseUrl}${detail!.posterPath}' : null;

          final movieObj = Movie(
            id: widget.movieId,
            title: title,
            overview: detail?.overview ?? widget.initialMovie?.overview,
            posterPath: detail?.posterPath ?? widget.initialMovie?.posterPath,
            backdropPath: backdrop,
            releaseDate: detail?.releaseDate ?? widget.initialMovie?.releaseDate,
            voteAverage: detail?.voteAverage ?? widget.initialMovie?.voteAverage ?? 0.0,
            voteCount: detail?.voteCount ?? widget.initialMovie?.voteCount ?? 0,
          );

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (backdropUrl != null)
                        CachedNetworkImage(
                          imageUrl: backdropUrl,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(color: surfaceColor),
                        )
                      else
                        Container(color: surfaceColor),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.4),
                              Theme.of(context).scaffoldBackgroundColor,
                            ],
                            stops: const [0.3, 0.7, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (posterUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: posterUrl,
                                width: 100,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                            ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (detail?.tagline != null && detail!.tagline!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '"${detail.tagline}"',
                                    style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                      fontSize: 12,
                                      color: isDark ? AppColors.primary : AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded, color: AppColors.starActive, size: 18),
                                    const SizedBox(width: 4),
                                    Text(
                                      AppFormatters.formatRating(detail?.voteAverage),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(Icons.access_time_rounded, size: 16, color: mutedTextColor),
                                    const SizedBox(width: 4),
                                    Text(
                                      AppFormatters.formatRuntime(detail?.runtime),
                                      style: TextStyle(fontSize: 12, color: mutedTextColor),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppFormatters.formatDate(detail?.releaseDate),
                                  style: TextStyle(fontSize: 12, color: mutedTextColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      BlocBuilder<WatchlistCubit, WatchlistState>(
                        builder: (context, watchState) {
                          final inWatchlist = watchState.watchlistIds.contains(widget.movieId);
                          final isWatched = watchState.watchedIds.contains(widget.movieId);

                          return Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    context.read<WatchlistCubit>().toggleWatchlist(movieObj);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(inWatchlist
                                            ? 'İzleme listesinden çıkarıldı.'
                                            : 'İzleme listesine eklendi!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    inWatchlist ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined,
                                    color: inWatchlist ? AppColors.primary : null,
                                  ),
                                  label: Text(inWatchlist ? 'Listemde' : 'İzleme Listesi'),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: inWatchlist ? AppColors.primary : borderColor,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    context.read<WatchlistCubit>().toggleWatched(movieObj);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(isWatched
                                            ? 'İzlenenlerden çıkarıldı.'
                                            : 'İzlendi olarak işaretlendi!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    isWatched ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                                    color: isWatched ? Colors.black : (isDark ? Colors.white : Colors.black87),
                                  ),
                                  label: Text(isWatched ? 'İzlendi' : 'İzledim'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isWatched ? AppColors.primary : surfaceLightColor,
                                    foregroundColor: isWatched ? Colors.black : (isDark ? Colors.white : Colors.black87),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      if (detail?.trailerKey != null) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _launchTrailer(detail!.trailerKey!),
                            icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.red),
                            label: const Text('Fragmanı YouTube\'da İzle'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: surfaceLightColor,
                              foregroundColor: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      const Text(
                        'Özet',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        detail?.overview ?? 'Bu film için henüz Türkçe özet bulunmuyor.',
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                      const SizedBox(height: 24),

                      if (detail != null && detail.genres.isNotEmpty) ...[
                        const Text(
                          'Türler',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: detail.genres
                              .map((g) => Chip(
                                    label: Text(g.name),
                                    backgroundColor: surfaceLightColor,
                                    side: BorderSide(color: borderColor),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 24),
                      ],

                      if (detail != null && detail.cast.isNotEmpty) ...[
                        const Text(
                          'Oyuncular',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 130,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: detail.cast.length,
                            itemBuilder: (context, index) {
                              final actor = detail.cast[index];
                              final photoUrl = actor.profilePath != null
                                  ? '${ApiConstants.imageBaseUrl}${actor.profilePath}'
                                  : null;

                              return Container(
                                width: 80,
                                margin: const EdgeInsets.only(right: 12),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor: surfaceLightColor,
                                      backgroundImage: photoUrl != null
                                          ? CachedNetworkImageProvider(photoUrl)
                                          : null,
                                      child: photoUrl == null
                                          ? const Icon(Icons.person, color: Colors.grey)
                                          : null,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      actor.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    if (actor.character != null)
                                      Text(
                                        actor.character!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 10, color: mutedTextColor),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'İncelemeler ve Yorumlar',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              final authState = context.read<AuthCubit>().state;
                              final userId = authState is Authenticated ? (authState.user?.uid ?? 'guest') : 'guest';
                              final userName = authState is Authenticated ? authState.displayName : 'SinemaSever';

                              RatingDialog.show(
                                context,
                                movie: movieObj,
                                userId: userId,
                                userName: userName,
                                onSubmit: (review) {
                                  context.read<ReviewCubit>().addReview(review);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('İncelemeniz başarıyla kaydedildi!')),
                                  );
                                },
                              );
                            },
                            icon: Icon(Icons.rate_review_rounded, size: 16, color: isDark ? AppColors.primary : AppColors.primaryDark),
                            label: Text('İnceleme Yaz', style: TextStyle(color: isDark ? AppColors.primary : AppColors.primaryDark)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      BlocBuilder<ReviewCubit, ReviewState>(
                        builder: (context, reviewState) {
                          if (reviewState.reviews.isEmpty) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              child: Text(
                                'Bu film için henüz bir inceleme yazılmamış. İlk incelemeyi siz yazın!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: mutedTextColor, fontSize: 13),
                              ),
                            );
                          }

                          return Column(
                            children: reviewState.reviews.map((rev) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: surfaceColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          rev.userName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.star_rounded, size: 16, color: AppColors.starActive),
                                            const SizedBox(width: 2),
                                            Text(
                                              '${rev.rating}/5',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      rev.comment,
                                      style: const TextStyle(fontSize: 13, height: 1.4),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      AppFormatters.formatDate(rev.createdAt),
                                      style: TextStyle(fontSize: 10, color: mutedTextColor),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
