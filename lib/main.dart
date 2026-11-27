import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'data/datasources/local/local_storage_service.dart';
import 'data/datasources/remote/firestore_data_source.dart';
import 'data/datasources/remote/tmdb_remote_data_source.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/movie_repository.dart';
import 'data/repositories/social_repository.dart';
import 'logic/auth/auth_cubit.dart';
import 'logic/movies/movie_cubit.dart';
import 'logic/movies/movie_detail_cubit.dart';
import 'logic/search/search_cubit.dart';
import 'logic/social/review_cubit.dart';
import 'logic/social/watchlist_cubit.dart';
import 'presentation/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase'i başlat (google-services.json ile)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  // .env dosyasını güvenle yükle
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env yüklenemezse varsayılan değerlerle devam et
  }

  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(prefs);

  // Network & Data Sources
  final apiClient = ApiClient();
  final tmdbDataSource = TmdbRemoteDataSource(apiClient);
  final firestoreDataSource = FirestoreDataSource(localStorage);

  // Repositories
  final movieRepository = MovieRepository(tmdbDataSource);
  final authRepository = AuthRepository(firestoreDataSource);
  final socialRepository = SocialRepository(firestoreDataSource);

  runApp(
    MovieTrackerRoot(
      prefs: prefs,
      localStorage: localStorage,
      movieRepository: movieRepository,
      authRepository: authRepository,
      socialRepository: socialRepository,
    ),
  );
}

class MovieTrackerRoot extends StatelessWidget {
  final SharedPreferences prefs;
  final LocalStorageService localStorage;
  final MovieRepository movieRepository;
  final AuthRepository authRepository;
  final SocialRepository socialRepository;

  const MovieTrackerRoot({
    super.key,
    required this.prefs,
    required this.localStorage,
    required this.movieRepository,
    required this.authRepository,
    required this.socialRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(prefs: prefs),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(authRepository),
        ),
        BlocProvider<MovieCubit>(
          create: (_) => MovieCubit(movieRepository),
        ),
        BlocProvider<MovieDetailCubit>(
          create: (_) => MovieDetailCubit(movieRepository),
        ),
        BlocProvider<SearchCubit>(
          create: (_) => SearchCubit(movieRepository, localStorage),
        ),
        BlocProvider<WatchlistCubit>(
          create: (ctx) {
            final cubit = WatchlistCubit(socialRepository);
            cubit.initUser('guest');
            return cubit;
          },
        ),
        BlocProvider<ReviewCubit>(
          create: (_) => ReviewCubit(socialRepository),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'MovieTracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
