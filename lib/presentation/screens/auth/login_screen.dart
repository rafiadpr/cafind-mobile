/// Cafind — Login / Get Started Screen
/// ======================================
/// Entry point for unauthenticated users.
///
/// Offers two sign-in options:
///   1. "Sign in with Google"   — real Firebase/Google OAuth
///   2. "Explore Anonymously"   — Firebase anonymous auth (for testing)
///
/// On successful sign-in, [authStateProvider] emits a non-null [User],
/// which triggers the router's redirect guard to navigate to /home.
/// This screen does NOT navigate manually — the guard handles it.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = false;
  String? _errorMessage;

  late final AnimationController _animController;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() { _loading = true; _errorMessage = null; });
    try {
      await signInWithGoogle();
      // No navigation needed — auth stream triggers the router guard
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Sign in failed. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleAnonymousSignIn() async {
    setState(() { _loading = true; _errorMessage = null; });
    try {
      await signInAnonymously();
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Could not sign in anonymously.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Ambient background gradient ─────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.6),
                radius: 1.0,
                colors: [Color(0x44E8A838), AppColors.background],
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeIn,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),

                    // ── Logo & tagline ──────────────────────────────────
                    const Icon(
                      Icons.local_cafe_rounded,
                      size: 72,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 20),
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'Caf',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextSpan(
                            text: 'ind',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Temukan cafe terbaik di Malang\nbertenaga AI & ulasan nyata',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),

                    const Spacer(flex: 3),

                    // ── Error message ───────────────────────────────────
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── Sign in with Google ─────────────────────────────
                    _SignInButton(
                      onPressed: _loading ? null : _handleGoogleSignIn,
                      loading: _loading,
                      icon: _GoogleIcon(),
                      label: 'Masuk dengan Google',
                      backgroundColor: AppColors.surfaceElevated,
                      foregroundColor: AppColors.textPrimary,
                      borderColor: AppColors.border,
                    ),

                    const SizedBox(height: 14),

                    // ── Divider ─────────────────────────────────────────
                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'atau',
                            style: TextStyle(
                              color: AppColors.textHint,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.border)),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── Explore anonymously ─────────────────────────────
                    _SignInButton(
                      onPressed: _loading ? null : _handleAnonymousSignIn,
                      loading: false,
                      icon: const Icon(
                        Icons.explore_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      label: 'Jelajahi Tanpa Akun',
                      backgroundColor: AppColors.primary.withValues(alpha: 0.10),
                      foregroundColor: AppColors.primary,
                      borderColor: AppColors.primary.withValues(alpha: 0.3),
                    ),

                    const SizedBox(height: 32),

                    // ── Disclaimer ──────────────────────────────────────
                    const Text(
                      'Dengan masuk, kamu menyetujui Syarat & Ketentuan\ndan Kebijakan Privasi Cafind.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textHint,
                        height: 1.6,
                      ),
                    ),

                    const Spacer(flex: 1),
                  ],
                ),
              ),
            ),
          ),

          // ── Full-screen loading overlay ─────────────────────────────────
          if (_loading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
