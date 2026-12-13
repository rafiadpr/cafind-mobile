import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/language_provider.dart';

/// Cafind — Onboarding Screen
/// ==========================
/// 3 swipeable slides explaining Cafind's core capabilities:
/// 1. Curated cafes in Malang with verified metadata.
/// 2. Recommendations based on review sentiment and semantic search.
/// 3. Interactive OpenStreetMap spatial exploration.
///
/// Features indicator dots, "Lewati" (Skip) action, and "Mulai" (Get Started) CTA.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    context.go(AppRoutes.login);
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final isDark = context.isDarkMode;

    final slides = [
      _SlideData(
        icon: Icons.local_cafe_rounded,
        title: strings.onboardingSlide1Title,
        description: strings.onboardingSlide1Desc,
        tags: [
          (Icons.verified_rounded, strings.onboardingSlide1Tag1),
          (Icons.access_time_rounded, strings.onboardingSlide1Tag2),
          (Icons.star_rounded, strings.onboardingSlide1Tag3),
        ],
      ),
      _SlideData(
        icon: Icons.psychology_rounded,
        title: strings.onboardingSlide2Title,
        description: strings.onboardingSlide2Desc,
        tags: [
          (Icons.coffee_rounded, strings.onboardingSlide2Tag1),
          (
            Icons.sentiment_very_satisfied_rounded,
            strings.onboardingSlide2Tag2,
          ),
          (Icons.wifi_rounded, strings.onboardingSlide2Tag3),
        ],
      ),
      _SlideData(
        icon: Icons.map_rounded,
        title: strings.onboardingSlide3Title,
        description: strings.onboardingSlide3Desc,
        tags: [
          (Icons.navigation_rounded, strings.onboardingSlide3Tag1),
          (Icons.location_on_rounded, strings.onboardingSlide3Tag2),
          (Icons.directions_walk_rounded, strings.onboardingSlide3Tag3),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Top Bar: Logo & Skip Action ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // App branding
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_cafe_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Caf',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: context.textPrimaryColor,
                                ),
                              ),
                              const TextSpan(
                                text: 'ind',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Skip Button ("Lewati")
                    if (_currentPage < 2)
                      TextButton(
                        onPressed: _goToLogin,
                        style: TextButton.styleFrom(
                          foregroundColor: context.textSecondaryColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          strings.skip,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48, height: 40),
                  ],
                ),
              ),
            ),

            // ─── Center: Swipeable PageView ──────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  final slide = slides[index];
                  return LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Slide Graphic Card
                            Center(
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      AppColors.primary.withValues(
                                        alpha: isDark ? 0.28 : 0.22,
                                      ),
                                      AppColors.primary.withValues(alpha: 0.05),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.35,
                                    ),
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 58,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 36),

                            // Title
                            Text(
                              slide.title,
                              style: Theme.of(context).textTheme.displayMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimaryColor,
                                    height: 1.2,
                                  ),
                            ),

                            const SizedBox(height: 16),

                            // Description
                            Text(
                              slide.description,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: context.textSecondaryColor,
                                    height: 1.6,
                                  ),
                            ),

                            const SizedBox(height: 24),

                            // Feature Badges
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: slide.tags
                                  .map(
                                    (t) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: context.surfaceElevatedColor,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: context.borderColor,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            t.$1,
                                            color: AppColors.primary,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              t.$2,
                                              style: TextStyle(
                                                color:
                                                    context.textSecondaryColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ─── Bottom Navigation Area: Dots & CTA ──────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
              child: Column(
                children: [
                  // Dot Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      slides.length,
                      (idx) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == idx ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == idx
                              ? AppColors.primary
                              : context.borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Actions
                  if (_currentPage < 2)
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: _goToLogin,
                            style: TextButton.styleFrom(
                              foregroundColor: context.textSecondaryColor,
                            ),
                            child: Text(
                              strings.skip,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _nextPage,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                            label: Text(strings.next),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _goToLogin,
                        icon: const Icon(Icons.check_circle_rounded, size: 20),
                        label: Text(strings.getStarted),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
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
}

class _SlideData {
  final IconData icon;
  final String title;
  final String description;
  final List<(IconData, String)> tags;

  const _SlideData({
    required this.icon,
    required this.title,
    required this.description,
    required this.tags,
  });
}
