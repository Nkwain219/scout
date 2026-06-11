import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/custom_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import 'role_selection_page.dart';

class WelcomePage extends StatelessWidget {
  final VoidCallback onSignUp;
  final VoidCallback onLogin;
  final VoidCallback onContinueAsGuest;

  const WelcomePage({
    super.key,
    required this.onSignUp,
    required this.onLogin,
    required this.onContinueAsGuest,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          // Background image with gradient overlay
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=800',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.primaryDark),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x33000000),
                    Color(0xDD1A1F36),
                  ],
                  stops: [0.0, 0.6],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xl),

                  // Logo
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.accentGold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.home_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Scout',
                        style: AppTextStyles.headingMedium.copyWith(
                          color: AppColors.textInverse,
                          fontFamily: 'PlayfairDisplay',
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Hero text
                  Text(
                    'Find Your\nDream Home.',
                    style: AppTextStyles.displayLarge.copyWith(
                      color: AppColors.textInverse,
                      fontSize: 42,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Discover premium properties curated\nfor your lifestyle.',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textInverse.withValues(alpha: 0.8),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Value props
                  _buildValueProp(Icons.search_rounded, 'Browse thousands of listings'),
                  const SizedBox(height: AppSpacing.sm),
                  _buildValueProp(Icons.calendar_today_rounded, 'Book viewings instantly'),
                  const SizedBox(height: AppSpacing.sm),
                  _buildValueProp(Icons.favorite_rounded, 'Save your favorites'),

                  const SizedBox(height: AppSpacing.xl),

                  // Buttons
                  PrimaryButton(
                    label: 'Get Started',
                    onPressed: onSignUp,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppOutlineButton(
                    label: 'Sign In',
                    onPressed: onLogin,
                    borderColor: AppColors.textInverse.withValues(alpha: 0.5),
                    textColor: AppColors.textInverse,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: onContinueAsGuest,
                      child: Text(
                        'Continue as Guest',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textInverse.withValues(alpha: 0.7),
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textInverse.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValueProp(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.accentGold.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.accentGold, size: 16),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          text,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textInverse.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}
