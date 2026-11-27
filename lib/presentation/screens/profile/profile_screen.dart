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

enum ProfileListTab { watched, watchlist }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileListTab _selectedTab = ProfileListTab.watched;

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
                const SizedBox(height: 20),

                // Tıklanabilir İki Buton (İzlenenler & İzleme Listesi)
                BlocBuilder<WatchlistCubit, WatchlistState>(
                  builder: (context, watchState) {
                    final allMovies = context.read<MovieCubit>().state.trendingMovies;
                    final watchedMovies = allMovies
                        .where((m) => watchState.watchedIds.contains(m.id))
                        .toList();
                    final watchlistMovies = allMovies
                        .where((m) => watchState.watchlistIds.contains(m.id))
                        .toList();

                    final isWatchedSelected = _selectedTab == ProfileListTab.watched;
                    final currentMovies = isWatchedSelected ? watchedMovies : watchlistMovies;
                    final currentTitle = isWatchedSelected ? 'İzlenen Filmler' : 'İzleme Listesi';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // İki Buton Yan Yana
                        Row(
                          children: [
                            // İzlenenler Butonu
                            Expanded(
                              child: _buildTabButton(
                                context,
                                title: 'İzlenenler',
                                count: watchState.watchedIds.length,
                                icon: Icons.check_circle_rounded,
                                activeColor: AppColors.primary,
                                isSelected: isWatchedSelected,
                                onTap: () {
                                  setState(() {
                                    _selectedTab = ProfileListTab.watched;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            // İzleme Listesi Butonu
                            Expanded(
                              child: _buildTabButton(
                                context,
                                title: 'İzleme Listesi',
                                count: watchState.watchlistIds.length,
                                icon: Icons.bookmark_rounded,
                                activeColor: AppColors.secondary,
                                isSelected: !isWatchedSelected,
                                onTap: () {
                                  setState(() {
                                    _selectedTab = ProfileListTab.watchlist;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Seçili Listenin Başlığı
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              currentTitle,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${currentMovies.length} film',
                              style: TextStyle(fontSize: 13, color: mutedTextColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Seçilen Listenin Filmleri (3 Sütunlu Grid Görünümü)
                        if (currentMovies.isEmpty)
                          _buildEmptyNotice(
                            context,
                            isWatchedSelected
                                ? 'Henüz izlediğiniz bir filmi işaretlemediniz.\nFilmleri keşfedip "İzledim" butonuna basarak buraya ekleyebilirsiniz.'
                                : 'İzleme listeniz henüz boş.\nİlgilendiğiniz filmleri "İzleme Listesi" butonuna basarak buraya kaydedebilirsiniz.',
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.55,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: currentMovies.length,
                            itemBuilder: (context, index) {
                              final movie = currentMovies[index];
                              return MovieCard(
                                movie: movie,
                                width: double.infinity,
                                height: 150,
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // TMDB Atıf & Yasal Bildirim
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

  Widget _buildTabButton(
    BuildContext context, {
    required String title,
    required int count,
    required IconData icon,
    required Color activeColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: isDark ? 0.15 : 0.1)
              : surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? activeColor : borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : mutedTextColor,
              size: 26,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? activeColor : null,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? activeColor : mutedTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.movie_filter_outlined, size: 40, color: mutedTextColor.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedTextColor, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}
