import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../authentication/domain/entities/user.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_event.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../favorites/data/services/favorites_service.dart';
import 'about_page.dart';
import 'terms_page.dart';
import 'privacy_policy_page.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback onEditProfile;
  final VoidCallback onMyBookings;
  final VoidCallback onMyProperties;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignUp;

  const ProfilePage({
    super.key,
    required this.onEditProfile,
    required this.onMyBookings,
    required this.onMyProperties,
    this.onSignIn,
    this.onSignUp,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FavoritesService _favoritesService = sl<FavoritesService>();
  int _favoritesCount = 0;

  @override
  void initState() {
    super.initState();
    _loadFavoritesCount();
  }

  Future<void> _loadFavoritesCount() async {
    final ids = await _favoritesService.getFavorites();
    if (mounted) setState(() => _favoritesCount = ids.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoadingState) return const ProfileShimmer();
          if (state is AuthAuthenticatedState) {
            return _buildProfile(context, state.user);
          }
          return _buildGuestProfile(context);
        },
      ),
    );
  }

  Widget _buildProfile(BuildContext context, UserEntity user) {
    return RefreshIndicator(
      onRefresh: () async => _loadFavoritesCount(),
      color: AppColors.primaryDark,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // Header gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.xxl),
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
              ),
              child: Column(
                children: [
                  // Avatar
                  user.avatar != null
                      ? CircleAvatar(
                          radius: 44,
                          backgroundImage: NetworkImage(user.avatar!),
                        )
                      : CircleAvatar(
                          radius: 44,
                          backgroundColor: AppColors.accentGold,
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                            style: AppTextStyles.displaySmall.copyWith(color: Colors.white),
                          ),
                        ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    user.name,
                    style: AppTextStyles.headingMedium.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    user.email,
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                  ),
                  if (user.phone != null && user.phone!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.phone!,
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.6)),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      user.isAgent ? '🏠 Agent' : '🔑 Customer',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.accentGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Stats for customer
            if (user.isCustomer)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(child: _StatCard(value: '$_favoritesCount', label: 'Favorites')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _StatCard(value: '—', label: 'Viewed')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _StatCard(value: '—', label: 'Bookings')),
                  ],
                ),
              ),

            // Menu items
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  _MenuItem(
                    icon: Icons.person_outline_rounded,
                    label: 'Edit Profile',
                    onTap: widget.onEditProfile,
                  ),
                  if (user.isCustomer)
                    _MenuItem(
                      icon: Icons.calendar_today_outlined,
                      label: 'My Bookings',
                      onTap: widget.onMyBookings,
                    ),
                  if (user.isAgent)
                    _MenuItem(
                      icon: Icons.home_work_outlined,
                      label: 'My Properties',
                      onTap: widget.onMyProperties,
                    ),
                  _MenuItem(
                    icon: Icons.notifications_outlined,
                    label: 'Notification Settings',
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    label: 'Help & Support',
                    onTap: () {},
                  ),
                  _MenuItem(
                    icon: Icons.description_outlined,
                    label: 'Terms of Service',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPage())),
                  ),
                  _MenuItem(
                    icon: Icons.privacy_tip_outlined,
                    label: 'Privacy Policy',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyPage())),
                  ),
                  _MenuItem(
                    icon: Icons.info_outline_rounded,
                    label: 'About Scout',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage())),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MenuItem(
                    icon: Icons.logout_rounded,
                    label: 'Log Out',
                    onTap: () => context.read<AuthBloc>().add(const AuthLogoutEvent()),
                    isDestructive: true,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestProfile(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.person_outline_rounded, size: 44, color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Browsing as Guest', style: AppTextStyles.headingSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Create a free account to save favourites, book viewings, and track your searches.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Sign Up — It\'s Free',
              onPressed: () {
                if (widget.onSignUp != null) {
                  widget.onSignUp!();
                } else {
                  // Trigger auth flow via bloc
                  context.read<AuthBloc>().add(const AuthLogoutEvent());
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppOutlineButton(
              label: 'Sign In',
              onPressed: () {
                if (widget.onSignIn != null) {
                  widget.onSignIn!();
                } else {
                  context.read<AuthBloc>().add(const AuthLogoutEvent());
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Subwidgets ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.headingMedium.copyWith(color: AppColors.primaryDark)),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: isDestructive ? AppColors.errorLight : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(
            color: isDestructive ? AppColors.error.withValues(alpha: 0.2) : AppColors.border,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isDestructive ? AppColors.error : AppColors.primaryDark, size: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(color: color, fontWeight: FontWeight.w500),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary, size: 20),
          ],
        ),
      ),
    );
  }
}
