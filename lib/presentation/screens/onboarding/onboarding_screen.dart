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
/// 2. AI vibe-matching powered by IndoBERT ABSA.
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
          (Icons.sentiment_very_satisfied_rounded, strings.onboardingSlide2Tag2),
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
