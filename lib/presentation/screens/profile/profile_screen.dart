/// Cafind — Profile Screen
/// =========================
/// Shows the currently signed-in user's info (from Firebase Auth)
/// and a Logout button that triggers automatic redirect back to /login.
///
/// Navigation on logout:
///   signOut() → FirebaseAuth emits null → authStateProvider emits null
///   → _AuthChangeNotifier notifies GoRouter → redirect guard fires
///   → user is sent to /login automatically.
///   This screen does NOT call context.go() manually.
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch auth state — rebuilds automatically if user changes
    final authAsync = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: authAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppColors.error)),
        ),
        data: (user) => _ProfileBody(user: user),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ProfileBody
// ─────────────────────────────────────────────────────────────────────────────

class _ProfileBody extends ConsumerStatefulWidget {
  final User? user;
  const _ProfileBody({required this.user});

  @override
  ConsumerState<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends ConsumerState<_ProfileBody> {
  bool _signingOut = false;
  bool _linking = false;

  Future<void> _handleSignOut() async {
    setState(() => _signingOut = true);
    try {
      await signOut();
      // Router guard automatically redirects to /login
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign out failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() => _signingOut = false);
      }
    }
  }

  /// TC-05: Upgrade anonymous account to Google.
  Future<void> _handleGuestUpgrade() async {
    setState(() => _linking = true);
    try {
      final result = await linkGoogleAccount();
      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun berhasil terhubung dengan Google!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
