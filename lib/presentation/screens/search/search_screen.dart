import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_tracker/logic/search/search_cubit.dart';
import 'package:movie_tracker/presentation/widgets/movie_card.dart';
import 'package:movie_tracker/presentation/widgets/shimmer_loading.dart';
import 'package:movie_tracker/presentation/widgets/empty_view.dart';
import 'package:movie_tracker/presentation/widgets/error_view.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Film Ara', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Arama Giriş Alanı
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              autofocus: false,
              decoration: InputDecoration(
                hintText: 'Film, yönetmen veya anahtar kelime...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<SearchCubit>().onQueryChanged('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                context.read<SearchCubit>().onQueryChanged(val);
                setState(() {});
              },
            ),
          ),

          // Sonuç ve Durum Gösterimi
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                // Initial State: Arama Geçmişi
                if (state.status == SearchStatus.initial) {
                  if (state.searchHistory.isEmpty) {
                    return const EmptyView(
                      title: 'Keşfetmeye Başlayın',
                      subtitle: 'İzlemek istediğiniz veya merak ettiğiniz filmleri aratın.',
                      icon: Icons.search_rounded,
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Son Aramalar',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            TextButton(
                              onPressed: () => context.read<SearchCubit>().clearHistory(),
                              child: const Text('Temizle', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: state.searchHistory.map((query) {
                            return ActionChip(
                              avatar: const Icon(Icons.history_rounded, size: 16),
                              label: Text(query),
                              onPressed: () {
                                _searchController.text = query;
                                context.read<SearchCubit>().performSearch(query);
                                setState(() {});
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                }

                // Loading
                if (state.status == SearchStatus.loading) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.6,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: 9,
                    itemBuilder: (_, index) => const ShimmerLoading(width: 100, height: 160),
                  );
                }

                // Empty State
                if (state.status == SearchStatus.empty) {
                  return EmptyView(
                    title: 'Sonuç Bulunamadı',
                    subtitle: '"${state.query}" için eşleşen film bulunamadı.',
                  );
                }

                // Error State
                if (state.status == SearchStatus.error) {
                  return ErrorView(
                    message: state.errorMessage ?? 'Arama yapılamadı.',
                    onRetry: () => context.read<SearchCubit>().performSearch(state.query),
                  );
                }

                // Success Grid
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.55,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: state.searchResults.length,
                  itemBuilder: (context, index) {
                    final movie = state.searchResults[index];
                    return MovieCard(
                      movie: movie,
                      width: double.infinity,
                      height: 150,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
