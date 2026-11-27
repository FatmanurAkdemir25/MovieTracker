import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_tracker/core/constants/app_colors.dart';
import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/logic/movies/movie_cubit.dart';
import 'package:movie_tracker/logic/movies/movie_state.dart';
import 'package:movie_tracker/presentation/widgets/movie_card.dart';
import 'package:movie_tracker/presentation/widgets/shimmer_loading.dart';
import 'package:movie_tracker/presentation/widgets/error_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.primary : AppColors.primaryDark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.movie_filter_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'MovieTracker',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
            ),
          ],
        ),
      ),
      body: BlocBuilder<MovieCubit, MovieState>(
        builder: (context, state) {
          if (state.status == MovieStatus.loading && state.trendingMovies.isEmpty) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(context, 'Günün Trendleri'),
                  const SizedBox(height: 12),
                  ShimmerLoading.movieRowPlaceholder(),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context, 'Vizyondakiler'),
                  const SizedBox(height: 12),
                  ShimmerLoading.movieRowPlaceholder(),
                ],
              ),
            );
          }

          if (state.status == MovieStatus.error && state.trendingMovies.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? 'Filmler alınamadı.',
              onRetry: () => context.read<MovieCubit>().loadInitialMovies(),
            );
          }

          final filteredTrending = state.selectedGenreId == null
              ? state.trendingMovies
              : state.trendingMovies
                  .where((m) => m.genreIds.contains(state.selectedGenreId))
                  .toList();

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: () => context.read<MovieCubit>().loadInitialMovies(),
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
                  context.read<MovieCubit>().loadMoreTrending();
                }
                return false;
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.genres.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: state.genres.length,
                          itemBuilder: (context, index) {
                            final genre = state.genres[index];
                            final isSelected = state.selectedGenreId == genre.id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(genre.name),
                                selected: isSelected,
                                onSelected: (_) {
                                  context.read<MovieCubit>().filterByGenre(genre.id);
                                },
                                selectedColor: primaryColor.withValues(alpha: 0.2),
                                checkmarkColor: primaryColor,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? primaryColor : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildSectionHeader(
                      context,
                      state.selectedGenreId == null ? 'Günün Trendleri' : 'Filtrelenen Trendler',
                      count: filteredTrending.length,
                    ),
                    const SizedBox(height: 12),
                    _buildMovieHorizontalList(context, filteredTrending),
                    const SizedBox(height: 24),
                    _buildSectionHeader(context, 'Vizyondaki Filmler'),
                    const SizedBox(height: 12),
                    _buildMovieHorizontalList(context, state.nowPlayingMovies),
                    const SizedBox(height: 24),
                    _buildSectionHeader(context, 'En Çok Beğenilenler'),
                    const SizedBox(height: 12),
                    _buildMovieHorizontalList(context, state.topRatedMovies),
                    const SizedBox(height: 24),
                    _buildSectionHeader(context, 'Popüler Filmler'),
                    const SizedBox(height: 12),
                    _buildMovieHorizontalList(context, state.popularMovies),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {int? count}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
            ),
          ),
          if (count != null)
            Text(
              '$count film',
              style: TextStyle(
                fontSize: 12,
                color: mutedTextColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMovieHorizontalList(BuildContext context, List<Movie> movies) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    if (movies.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Text(
          'Bu kategoride film bulunamadı.',
          style: TextStyle(color: mutedTextColor),
        ),
      );
    }

    return SizedBox(
      height: 235,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return MovieCard(movie: movie);
        },
      ),
    );
  }
}
