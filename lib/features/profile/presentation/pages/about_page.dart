import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('About Scout'),
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero section
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.home_rounded, color: AppColors.accentGold, size: 48),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Scout',
                    style: AppTextStyles.displaySmall.copyWith(color: AppColors.primaryDark),
                  ),
                  Text(
                    'Real Estate Simplified',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            _SectionHeader('Our Mission'),
            _SectionText(
              'To empower every Cameroonian with the tools and information needed to make confident real estate decisions. We strive to eliminate the hassle of traditional house hunting by providing verified listings, direct communication with agents, and a secure environment for all transactions.'
            ),
            
            const SizedBox(height: AppSpacing.xl),

            _SectionHeader('Why Choose Scout?'),
            _BulletPoint('Verified Listings', 'We prioritize quality over quantity. Our team works diligently to ensure that every property listed on Scout is genuine and accurately represented.'),
            _BulletPoint('Direct Connections', 'Chat directly with agents and property owners. No middlemen, no unnecessary commissions.'),
            _BulletPoint('Localized Experience', 'Built for Cameroon, by Cameroonians. We understand the nuances of the local market, from the specific needs of residents in Douala and Yaoundé to the unique property landscapes of Bamenda and Limbe.'),
            _BulletPoint('Innovation', 'We leverage technology to provide features like virtual tours, detailed neighborhood insights, and instant booking requests.'),

            const SizedBox(height: AppSpacing.xl),

            _SectionHeader('Our Commitment'),
            _SectionText(
              'We are committed to fostering a trustworthy community. Whether you are a student looking for a studio, a family searching for a villa, or an investor seeking commercial land, Scout is your partner in navigating the real estate landscape.'
            ),

            const SizedBox(height: AppSpacing.xxl),
            
            Center(
              child: Text(
                'Join us in redefining real estate in Cameroon.',
                style: AppTextStyles.headingSmall.copyWith(color: AppColors.accentTeal),
                textAlign: TextAlign.center,
              ),
            ),
            
             const SizedBox(height: AppSpacing.xxl),
             Center(
               child: Text(
                 'Version 1.0.0',
                 style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
               ),
             ),
             const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTextStyles.headingSmall.copyWith(color: AppColors.primaryDark),
      ),
    );
  }
}

class _SectionText extends StatelessWidget {
  final String text;
  const _SectionText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.textSecondary,
        height: 1.6,
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String title;
  final String text;
  const _BulletPoint(this.title, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: AppColors.accentGold),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
