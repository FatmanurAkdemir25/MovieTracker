import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_tracker/core/constants/app_colors.dart';
import 'package:movie_tracker/core/theme/theme_cubit.dart';
import 'package:movie_tracker/logic/auth/auth_cubit.dart';
import 'package:movie_tracker/logic/auth/auth_state.dart';
import 'package:movie_tracker/logic/social/watchlist_cubit.dart';
import 'package:movie_tracker/logic/movies/movie_cubit.dart';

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
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final isAuth = authState is Authenticated;
          final userName = isAuth ? authState.displayName : 'Misafir Kullanıcı';
          final userEmail = isAuth ? authState.email : 'Giriş yapılmadı';

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Kullanıcı Bilgisi Kartı
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'M',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              userEmail,
                              style: TextStyle(fontSize: 13, color: mutedTextColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Kütüphanem & Listelerim Bölümü
                const Text(
                  'Kütüphanem',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                ),
                const SizedBox(height: 12),

                BlocBuilder<WatchlistCubit, WatchlistState>(
                  builder: (context, watchState) {
                    final allMovies = context.read<MovieCubit>().state.trendingMovies;
                    final watchedMovies = allMovies
                        .where((m) => watchState.watchedIds.contains(m.id))
                        .toList();
                    final watchlistMovies = allMovies
                        .where((m) => watchState.watchlistIds.contains(m.id))
                        .toList();

                    return Container(
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          // İzlenen Filmler Satırı
                          _buildNavigationTile(
                            context,
                            icon: Icons.check_circle_rounded,
                            iconColor: AppColors.primary,
                            title: 'İzlenen Filmler',
                            subtitle: '${watchedMovies.length} film kaydettiniz',
                            badgeCount: watchedMovies.length,
                            onTap: () {
                              context.push(
                                '/profile/movies',
                                extra: {
                                  'title': 'İzlenen Filmler',
                                  'movies': watchedMovies,
                                  'emptyMessage': 'Henüz izlediğiniz bir filmi işaretlemediniz.\nDetay sayfasındaki "İzledim" butonuna basarak ekleyebilirsiniz.',
                                },
                              );
                            },
                          ),
                          Divider(height: 1, color: borderColor, indent: 56),

                          // İzleme Listesi Satırı
                          _buildNavigationTile(
                            context,
                            icon: Icons.bookmark_rounded,
                            iconColor: AppColors.secondary,
                            title: 'İzleme Listem',
                            subtitle: '${watchlistMovies.length} film izlenmeyi bekliyor',
                            badgeCount: watchlistMovies.length,
                            onTap: () {
                              context.push(
                                '/profile/movies',
                                extra: {
                                  'title': 'İzleme Listem',
                                  'movies': watchlistMovies,
                                  'emptyMessage': 'İzleme listeniz henüz boş.\nİlgilendiğiniz filmleri "İzleme Listesi" butonuna basarak kaydedebilirsiniz.',
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 3. Ayarlar & Tercihler Bölümü
                const Text(
                  'Tercihler',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                ),
                const SizedBox(height: 12),

                Container(
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      // Koyu Tema Switch
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: (isDark ? AppColors.primary : Colors.amber).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                            color: isDark ? AppColors.primary : Colors.amber[800],
                            size: 22,
                          ),
                        ),
                        title: const Text('Karanlık Mod', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          isDark ? 'Koyu sinema teması açık' : 'Aydınlık tema açık',
                          style: TextStyle(fontSize: 12, color: mutedTextColor),
                        ),
                        trailing: Switch(
                          value: isDark,
                          activeThumbColor: AppColors.primary,
                          onChanged: (_) {
                            context.read<ThemeCubit>().toggleTheme();
                          },
                        ),
                      ),
                      Divider(height: 1, color: borderColor, indent: 56),

                      // Giriş / Çıkış Satırı
                      if (!isAuth)
                        ListTile(
                          onTap: () => context.push('/login'),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.login_rounded, color: AppColors.primary, size: 22),
                          ),
                          title: const Text('Giriş Yap / Kayıt Ol', style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('Hesabınıza giriş yapın', style: TextStyle(fontSize: 12, color: mutedTextColor)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                        )
                      else
                        ListTile(
                          onTap: () => context.read<AuthCubit>().signOut(),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 22),
                          ),
                          title: const Text('Oturumu Kapat', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.error)),
                          subtitle: Text('Çıkış yapmak için dokunun', style: TextStyle(fontSize: 12, color: mutedTextColor)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 4. TMDB Atıf & Yasal Bildirim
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

  Widget _buildNavigationTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required int badgeCount,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: mutedTextColor)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badgeCount.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: iconColor,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: mutedTextColor),
        ],
      ),
    );
  }
}
