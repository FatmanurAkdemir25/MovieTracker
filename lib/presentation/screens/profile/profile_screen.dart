import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_tracker/core/constants/app_colors.dart';
import 'package:movie_tracker/core/theme/theme_cubit.dart';
import 'package:movie_tracker/logic/auth/auth_cubit.dart';
import 'package:movie_tracker/logic/auth/auth_state.dart';
import 'package:movie_tracker/logic/social/watchlist_cubit.dart';
import 'package:movie_tracker/logic/movies/movie_cubit.dart';
import 'package:movie_tracker/presentation/widgets/movie_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilim', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            tooltip: 'Tema Değiştir',
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final isAuth = authState is Authenticated;
          final userName = isAuth ? authState.displayName : 'Misafir Kullanıcı';
          final userEmail = isAuth ? authState.email : 'Giriş yapılmadı';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kullanıcı Bilgisi Kartı
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'M',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              userEmail,
                              style: TextStyle(fontSize: 13, color: mutedTextColor),
                            ),
                          ],
                        ),
                      ),
                      if (!isAuth)
                        ElevatedButton(
                          onPressed: () => context.push('/login'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(80, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Giriş Yap', style: TextStyle(fontSize: 12)),
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                          tooltip: 'Çıkış Yap',
                          onPressed: () {
                            context.read<AuthCubit>().signOut();
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Watchlist ve Watched Sayıları
                BlocBuilder<WatchlistCubit, WatchlistState>(
                  builder: (context, watchState) {
                    final allMovies = context.read<MovieCubit>().state.trendingMovies;
                    final watchlistMovies = allMovies
                        .where((m) => watchState.watchlistIds.contains(m.id))
                        .toList();
                    final watchedMovies = allMovies
                        .where((m) => watchState.watchedIds.contains(m.id))
                        .toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // İstatistik Satırı
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                title: 'İzlenenler',
                                count: watchState.watchedIds.length,
                                icon: Icons.check_circle_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                title: 'İzleme Listesi',
                                count: watchState.watchlistIds.length,
                                icon: Icons.bookmark_rounded,
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // İzleme Listesi Önizleme
                        const Text(
                          'İzleme Listem',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        if (watchlistMovies.isEmpty)
                          _buildEmptyNotice(context, 'Henüz izleme listenize film eklemediniz.')
                        else
                          SizedBox(
                            height: 235,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: watchlistMovies.length,
                              itemBuilder: (context, index) => MovieCard(movie: watchlistMovies[index]),
                            ),
                          ),

                        const SizedBox(height: 24),

                        // İzlenen Filmler Önizleme
                        const Text(
                          'İzlediğim Filmler',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        if (watchedMovies.isEmpty)
                          _buildEmptyNotice(context, 'Henüz izlediğiniz bir filmi işaretlemediniz.')
                        else
                          SizedBox(
                            height: 235,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: watchedMovies.length,
                              itemBuilder: (context, index) => MovieCard(movie: watchedMovies[index]),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // TMDB Atıf & Yasal Bildirim (TMDB API zorunlu kuralı)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hakkında & Atıf',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Bu ürün, TMDB API\'sini kullanır ancak TMDB tarafından onaylanmamış veya sertifikalandırılmamıştır.',
                        style: TextStyle(fontSize: 12, color: mutedTextColor, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count.toString(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: mutedTextColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyNotice(BuildContext context, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: mutedTextColor, fontSize: 13),
      ),
    );
  }
}
