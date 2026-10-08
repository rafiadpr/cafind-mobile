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

                    // Email
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // UID chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'UID: ${user?.uid.substring(0, 12) ?? '—'}...',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── Menu Items ────────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // TC-12: Navigate to saved cafes list
              _MenuItem(
                icon: Icons.bookmark_border_rounded,
                label: strings.savedCafes,
                onTap: () => context.push(AppRoutes.savedCafes),
              ),
              _MenuItem(
                icon: Icons.history_rounded,
                label: strings.searchHistory,
                onTap: () {}, // TODO: implement search history
              ),
              // TC-14: Navigate to my reviews
              _MenuItem(
                icon: Icons.star_border_rounded,
                label: strings.myReviews,
                onTap: () => context.push(AppRoutes.myReviews),
              ),
              // TC-15: Navigate to settings
              _MenuItem(
                icon: Icons.settings_outlined,
                label: strings.settings,
                onTap: () => context.push(AppRoutes.settings),
              ),

              const SizedBox(height: 8),
              Divider(color: context.borderColor),
              const SizedBox(height: 8),

              // TC-05: Anonymous upgrade CTA — now wired to linkGoogleAccount()
              if (isAnonymous)
                _UpgradeBanner(
                  loading: _linking,
                  onSignIn: _linking ? null : _handleGuestUpgrade,
                ),

              const SizedBox(height: 16),

              // ── Logout Button ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _signingOut ? null : _handleSignOut,
                  icon: _signingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.error,
                          ),
                        )
                      : const Icon(Icons.logout_rounded, size: 20),
                  label: Text(_signingOut ? '${strings.signOut}...' : strings.signOut),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ]),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _MenuItem
// ─────────────────────────────────────────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: context.textSecondaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: context.textPrimaryColor,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.textHintColor,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _UpgradeBanner — CTA for anonymous users to link a real account (TC-05)
// ─────────────────────────────────────────────────────────────────────────────

class _UpgradeBanner extends StatelessWidget {
  final VoidCallback? onSignIn;
  final bool loading;

  const _UpgradeBanner({required this.onSignIn, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Simpan cafe favorit & riwayat pencarianmu\ndengan akun Google.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              : TextButton(
                  onPressed: onSignIn,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Daftar', style: TextStyle(fontSize: 13)),
                ),
        ],
      ),
    );
  }
}
