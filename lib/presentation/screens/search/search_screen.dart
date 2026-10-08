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
