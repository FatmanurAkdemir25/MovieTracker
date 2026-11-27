import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/movie_repository.dart';
import 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  final MovieRepository _movieRepository;

  MovieDetailCubit(this._movieRepository) : super(const MovieDetailState());

  Future<void> loadMovieDetails(int movieId) async {
    emit(state.copyWith(status: MovieDetailStatus.loading));
    try {
      final detail = await _movieRepository.getMovieDetails(movieId);
      emit(state.copyWith(
        status: MovieDetailStatus.success,
        movieDetail: detail,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MovieDetailStatus.error,
        errorMessage: 'Film detayları alınamadı: ${e.toString()}',
      ));
    }
  }
}
