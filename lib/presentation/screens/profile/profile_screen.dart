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
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menghubungkan akun. Coba lagi.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final user = widget.user;
    final isAnonymous = user?.isAnonymous ?? false;
    final displayName = isAnonymous
        ? strings.anonymousUser
        : (user?.displayName ?? 'Pengguna Cafind');
    final email = isAnonymous ? strings.noAccountEmail : (user?.email ?? '-');
    final photoUrl = user?.photoURL;

    return CustomScrollView(
      slivers: [
        // ── Header ───────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.isDarkMode ? const Color(0xFF1C1814) : const Color(0xFFF2ECE1),
                  context.backgroundColor,
                ],
              ),
            ),

            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  children: [
                    // Avatar
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          backgroundImage:
                              photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null
                              ? Icon(
                                  isAnonymous
                                      ? Icons.person_outline_rounded
                                      : Icons.person_rounded,
                                  size: 52,
                                  color: AppColors.primary,
                                )
                              : null,
                        ),
                        if (isAnonymous)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.warning,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Tamu',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Name
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 6),
