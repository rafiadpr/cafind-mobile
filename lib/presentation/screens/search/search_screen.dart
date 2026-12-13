import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/cafe_entity.dart';
import '../../providers/language_provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/cafe_card.dart';

/// Available ABSA aspect chips for quick filter selection.
const _availableAspects = [
  'wifi cepat',
  'harga murah',
  'suasana nyaman',
  'kopi enak',
  'makanan enak',
  'tempat luas',
  'parkir mudah',
  'cocok kerja',
  'AC dingin',
  'view bagus',
];

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    super.key,
    this.initialQuery,
    this.initialAspects = const [],
  });

  final String? initialQuery;
  final List<String> initialAspects;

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
    _restoreSearch();
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery ||
        !listEquals(oldWidget.initialAspects, widget.initialAspects)) {
      _restoreSearch();
    }
  }

  void _restoreSearch() {
    final query = widget.initialQuery;
    final aspects = widget.initialAspects
        .where(_availableAspects.contains)
        .toList();
    if (query == null && aspects.isEmpty) return;
    _searchController.text = query ?? '';
    _tabController.index = aspects.isEmpty ? 0 : 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (aspects.isNotEmpty) {
        ref.read(selectedAspectsProvider.notifier).set(aspects);
        ref.read(recommendationResultsProvider.notifier).recommend(aspects);
      } else if (query != null && query.trim().isNotEmpty) {
        _handleSearch(query);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    if (query.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(stringsProvider).searchEmptyPrompt),
          duration: const Duration(seconds: 2),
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
    final submittedQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final recommendResults = ref.watch(recommendationResultsProvider);
    final selectedAspects = ref.watch(selectedAspectsProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Header ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(
                strings.searchTitle,
                style: Theme.of(context).textTheme.displayMedium,
              ),
            ),

            // ---- Tab Bar ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: TabBar(
                controller: _tabController,
                onTap: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                labelColor: context.isDarkMode
                    ? primaryColor
                    : AppColors.accent,
                unselectedLabelColor: context.textSecondaryColor,
                indicatorColor: primaryColor,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: context.borderColor,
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
                  _SemanticSearchTab(
                    controller: _searchController,
                    results: searchResults,
                    strings: strings,
                    submittedQuery: submittedQuery,
                    onSearch: _handleSearch,
                    onClear: () {
                      _searchController.clear();
                      ref.read(searchResultsProvider.notifier).clear();
                    },
                  ),

                  _AbsaFilterTab(
                    selectedAspects: selectedAspects,
                    results: recommendResults,
                    strings: strings,
                    onRetry: selectedAspects.isEmpty
                        ? null
                        : () => ref
                              .read(recommendationResultsProvider.notifier)
                              .recommend(selectedAspects),
                    onToggleAspect: (aspect) {
                      final updatedAspects = ref
                          .read(selectedAspectsProvider.notifier)
                          .toggle(aspect);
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

class _SemanticSearchTab extends StatelessWidget {
  final TextEditingController controller;
  final AsyncValue<List<CafeEntity>> results;
  final AppStrings strings;
  final String submittedQuery;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;

  const _SemanticSearchTab({
    required this.controller,
    required this.results,
    required this.strings,
    required this.submittedQuery,
    required this.onSearch,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => Semantics(
              identifier: 'semantic-query',
              child: TextField(
                controller: controller,
                onSubmitted: onSearch,
                onChanged: (query) {
                  if (query.isEmpty) onClear();
                },
                textInputAction: TextInputAction.search,
                style: TextStyle(color: context.textPrimaryColor),
                decoration: InputDecoration(
                  hintText: strings.searchHint,
                  hintStyle: Theme.of(context).textTheme.bodyMedium,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: context.textSecondaryColor,
                  ),
                  suffixIcon: value.text.isNotEmpty
                      ? IconButton(
                          tooltip: strings.clearSearch,
                          icon: Icon(
                            Icons.clear_rounded,
                            color: context.textSecondaryColor,
                          ),
                          onPressed: onClear,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: results.when(
            data: (cafes) {
              if (cafes.isEmpty) {
                return Center(
                  child: Text(
                    submittedQuery.isEmpty
                        ? strings.searchIdlePrompt
                        : strings.noRecommendationsFound,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.textSecondaryColor),
                  ),
                );
              }
              final matches = cafes
                  .where((cafe) => cafe.searchMatch != CafeSearchMatch.popular)
                  .toList();
              final popular = cafes.where(
                (cafe) => cafe.searchMatch == CafeSearchMatch.popular,
              );

              CafeCard card(CafeEntity cafe, {String? matchLabel}) => CafeCard(
                cafe: cafe,
                showTopAspect: false,
                matchLabel: matchLabel,
                onTap: () => context.push(AppRoutes.cafeDetailPath(cafe.id)),
              );

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (matches.every(
                    (cafe) => cafe.searchMatch == CafeSearchMatch.partial,
                  ))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        matches.isEmpty
                            ? strings.noRecommendationsFound
                            : strings.searchPartialOnly,
                        style: TextStyle(color: context.textSecondaryColor),
                      ),
                    ),
                  for (final cafe in matches)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: card(
                        cafe,
                        matchLabel: switch (cafe.searchMatch) {
                          CafeSearchMatch.name => strings.searchNameMatch,
                          CafeSearchMatch.review => strings.searchReviewMatch,
                          CafeSearchMatch.partial => strings.searchPartialMatch,
                          _ => null,
                        },
                      ),
                    ),
                  if (popular.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 10),
                      child: Text(
                        strings.popularCafes,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    for (final cafe in popular)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: card(cafe),
                      ),
                  ],
                ],
              );
            },
            loading: () => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    'Menjalankan pencarian semantik SBERT…',
                    style: TextStyle(
                      color: context.textSecondaryColor,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            error: (e, _) {
              if (e is EmptySearchQueryException) {
                return Center(child: Text(strings.searchEmptyPrompt));
              }
              return _SearchFailure(
                strings: strings,
                onRetry: submittedQuery.isEmpty
                    ? null
                    : () => onSearch(submittedQuery),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AbsaFilterTab extends StatelessWidget {
  final List<String> selectedAspects;
  final AsyncValue<List<CafeEntity>> results;
  final AppStrings strings;
  final VoidCallback? onRetry;
  final ValueChanged<String> onToggleAspect;

  const _AbsaFilterTab({
    required this.selectedAspects,
    required this.results,
    required this.strings,
    required this.onRetry,
    required this.onToggleAspect,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final selectedLabelColor = context.isDarkMode
        ? primaryColor
        : AppColors.accent;

    return CustomScrollView(
      key: const ValueKey('absa-filter-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Pilih aspek yang kamu inginkan:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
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
                  selectedColor: primaryColor.withValues(alpha: 0.2),
                  checkmarkColor: selectedLabelColor,
                  labelStyle: TextStyle(
                    color: selected
                        ? selectedLabelColor
                        : context.textSecondaryColor,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  side: BorderSide(
                    color: selected ? primaryColor : context.borderColor,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        results.when(
          data: (cafes) {
            if (cafes.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    selectedAspects.isEmpty
                        ? strings.selectAspectsPrompt
                        : strings.noRecommendationsFound,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.textSecondaryColor),
                  ),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.separated(
                itemCount: cafes.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Text(
                      strings.filterReviewDateHint,
                      style: TextStyle(color: context.textSecondaryColor),
                    );
                  }
                  final cafe = cafes[i - 1];
                  return CafeCard(
                    cafe: cafe,
                    showTopAspect: false,
                    matchLabel: switch (cafe.matchesAllCriteria) {
                      true => strings.filterAllCriteria,
                      false => strings.searchPartialMatch,
                      null => null,
                    },
                    onTap: () =>
                        context.push(AppRoutes.cafeDetailPath(cafe.id)),
                  );
                },
              ),
            );
          },
          loading: () => SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    'Memuat rekomendasi…',
                    style: TextStyle(
                      color: context.textSecondaryColor,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          error: (_, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: _SearchFailure(strings: strings, onRetry: onRetry),
          ),
        ),
      ],
    );
  }
}

class _SearchFailure extends StatelessWidget {
  const _SearchFailure({required this.strings, required this.onRetry});

  final AppStrings strings;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            strings.searchFailed,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.textSecondaryColor),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text(strings.tryAgain)),
        ],
      ),
    );
  }
}
