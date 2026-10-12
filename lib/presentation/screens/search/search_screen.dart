import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/language_provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/cafe_card.dart';

/// Available ABSA aspect chips for quick filter selection.
const _availableAspects = [
  'wifi cepat', 'harga murah', 'suasana nyaman', 'kopi enak',
  'makanan enak', 'tempat luas', 'parkir mudah', 'cocok kerja',
  'AC dingin', 'view bagus',
];

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// TC-08: validate before searching; show Indonesian snackbar on empty query.
  void _handleSearch(String query) {
    if (query.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan kriteria pencarian'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    ref.read(searchResultsProvider.notifier).search(query);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final recommendResults = ref.watch(recommendationResultsProvider);
    final selectedAspects = ref.watch(selectedAspectsProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Header ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(strings.searchTitle, style: Theme.of(context).textTheme.displayMedium),
            ),


            // ---- Tab Bar ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textHint,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: AppColors.border,
                tabs: const [
                  Tab(text: 'Semantic Search'),
                  Tab(text: 'ABSA Filter'),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // ---- Tab 1: Semantic Search (SBERT) ----
                  _SemanticSearchTab(
                    controller: _searchController,
                    results: searchResults,
                    onSearch: _handleSearch,
                    onClear: () {
                      _searchController.clear();
                      ref.read(searchResultsProvider.notifier).clear();
                    },
                  ),

                  // ---- Tab 2: ABSA Aspect Filter ----
                  _AbsaFilterTab(
                    selectedAspects: selectedAspects,
                    results: recommendResults,
                    // TC-10: toggle() returns the updated list synchronously,
                    // eliminating the race condition with recommend().
                    onToggleAspect: (aspect) {
                      final updatedAspects =
                          ref.read(selectedAspectsProvider.notifier).toggle(aspect);
                      ref
                          .read(recommendationResultsProvider.notifier)
                          .recommend(updatedAspects);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Semantic Search Tab ----

class _SemanticSearchTab extends StatelessWidget {
  final TextEditingController controller;
  final AsyncValue results;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;

  const _SemanticSearchTab({
    required this.controller,
    required this.results,
    required this.onSearch,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: controller,
            onSubmitted: onSearch,
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'cafe dengan wifi kencang dan suasana tenang...',
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColors.textHint),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded,
                          color: AppColors.textHint),
                      onPressed: onClear,
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: results.when(
            data: (cafes) {
              if (cafes.isEmpty) {
                return const Center(
                  child: Text(
                    'Ketik kueri pencarian\nlalu tekan enter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textHint),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: cafes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => CafeCard(
                  cafe: cafes[i],
                  onTap: () => context.push(
                    AppRoutes.cafeDetailPath(cafes[i].id),
                  ),
                ),
              );
            },
            loading: () => const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 12),
                  Text('Menjalankan pencarian semantik SBERT…',
                      style: TextStyle(color: AppColors.textHint, fontSize: 13)),
                ],
              ),
            ),
            // TC-09: Show friendly message instead of raw error string.
            error: (e, _) {
              // EmptySearchQueryException is handled upstream via SnackBar (TC-08).
              // All other errors (including HTTP 500 from emoji/special chars) show
              // the generic no-result message.
              final msg = _errorMessage(e);
              return Center(
                child: Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// TC-09: Maps exceptions to Indonesian user-facing messages.
  String _errorMessage(Object error) {
    // Empty query (TC-08) — handled by SnackBar already; show empty hint.
    if (error.toString().contains('EmptySearchQueryException')) {
      return 'Ketik kueri pencarian\nlalu tekan enter.';
    }
    // Any server/network error — show friendly Indonesian message (TC-09)
    return 'Tidak ada rekomendasi yang sesuai';
  }
}

// ---- ABSA Filter Tab ----

class _AbsaFilterTab extends StatelessWidget {
  final List<String> selectedAspects;
  final AsyncValue results;
  final ValueChanged<String> onToggleAspect;

  const _AbsaFilterTab({
    required this.selectedAspects,
    required this.results,
    required this.onToggleAspect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Pilih aspek yang kamu inginkan:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableAspects.map((aspect) {
              final selected = selectedAspects.contains(aspect);
              return FilterChip(
                label: Text(aspect),
                selected: selected,
                onSelected: (_) => onToggleAspect(aspect),
                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color:
                      selected ? AppColors.primary : AppColors.border,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: results.when(
            data: (cafes) {
              if (cafes.isEmpty) {
                return const Center(
                  child: Text(
                    'Pilih aspek di atas\nuntuk mendapatkan rekomendasi AI.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textHint),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: cafes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => CafeCard(
                  cafe: cafes[i],
                  onTap: () => context.push(
                    AppRoutes.cafeDetailPath(cafes[i].id),
                  ),
                ),
              );
            },
            loading: () => const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 12),
                  Text('Menjalankan IndoBERT ABSA…',
                      style:
                          TextStyle(color: AppColors.textHint, fontSize: 13)),
                ],
              ),
            ),
            error: (e, _) => const Center(
              child: Text(
                'Tidak ada rekomendasi yang sesuai',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
