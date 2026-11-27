import 'package:flutter/material.dart';
import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/presentation/widgets/empty_view.dart';
import 'package:movie_tracker/presentation/widgets/movie_card.dart';

class MovieListScreen extends StatelessWidget {
  final String title;
  final List<Movie> movies;
  final String emptyMessage;

  const MovieListScreen({
    super.key,
    required this.title,
    required this.movies,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '$title (${movies.length})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: movies.isEmpty
          ? EmptyView(
              title: title,
              subtitle: emptyMessage,
              icon: Icons.movie_filter_outlined,
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.55,
                crossAxisSpacing: 10,
                mainAxisSpacing: 16,
              ),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return MovieCard(
                  movie: movie,
                  width: double.infinity,
                  height: 150,
                );
              },
            ),
    );
  }
}
