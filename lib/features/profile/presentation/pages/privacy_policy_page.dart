import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Effective Date: February 19, 2026',
              style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.xl),

            _PolicySection(
              title: '1. Introduction',
              content: 'At Scout, we respect your privacy and are committed to protecting your personal data. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you visit our mobile application.',
            ),

            _PolicySection(
              title: '2. Information We Collect',
              content: 'We may collect information about you in a variety of ways:\n\n'
                  '• Personal Data: Name, address, email, phone number, and demographic info when you register.\n'
                  '• Derivative Data: Information our servers automatically collect when you access the App (usage logs, interactions).\n'
                  '• Geo-Location: We may request access to location data to provide map-based services.',
            ),

            _PolicySection(
              title: '3. Use of Your Information',
              content: 'We use collected information to:\n'
                  '• Create and manage your account.\n'
                  '• Process bookings and transactions.\n'
                  '• Email you regarding your account.\n'
                  '• Customize and improve your app experience.\n'
                  '• Notify you of updates and new features.',
            ),

            _PolicySection(
              title: '4. Disclosure of Information',
              content: 'We may share your information:\n'
                  '• By Law: To comply with legal process or protect rights.\n'
                  '• Service Providers: With third parties performing services for us (hosting, analytics, etc.).',
            ),

            _PolicySection(
              title: '5. Security',
              content: 'We use administrative, technical, and physical security measures to help protect your personal information. However, no security measures are perfect or impenetrable.',
            ),

            _PolicySection(
              title: '6. Contact Us',
              content: 'If you have questions about this Privacy Policy, please contact us at:\n\n'
                  'Scout Support Team\n'
                  'Douala, Cameroon\n'
                  'support@scout.cm',
            ),
            
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.headingSmall.copyWith(fontSize: 16),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            content,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
