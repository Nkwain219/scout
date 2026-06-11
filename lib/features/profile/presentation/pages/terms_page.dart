import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
              'Last Updated: February 19, 2026',
              style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.xl),

            _TermSection(
              title: '1. Introduction',
              content: 'Welcome to Scout. By accessing or using our mobile application and services, you agree to be bound by these Terms of Service. If you do not agree to these terms, please do not use our services. Scout is operated in accordance with the laws of the Republic of Cameroon.',
            ),

            _TermSection(
              title: '2. Eligibility',
              content: 'You must be at least 18 years old to use Scout. By using our services, you represent and warrant that you have the right, authority, and capacity to enter into this agreement and to abide by all of the terms and conditions set forth herein.',
            ),

            _TermSection(
              title: '3. User Accounts',
              content: 'To access certain features of the application, you may be required to register for an account. You agree to provide accurate, current, and complete information during the registration process and to update such information to keep it accurate, current, and complete. You are responsible for safeguarding your password and for all activities that occur under your account.',
            ),

            _TermSection(
              title: '4. Property Listings and Bookings',
              content: 'Scout serves as a platform to connect property seekers with property owners and agents. We do not own or manage the properties listed on our platform.\n\n'
                  '• Accuracy: Agents are responsible for the accuracy of their listings. Scout does not guarantee the accuracy of property descriptions, prices, or availability.\n'
                  '• Bookings: Booking a viewing through Scout is a request to the agent. It does not constitute a binding contract until confirmed by the agent.\n'
                  '• Fees: While browsing is free, certain premium features or services may incur fees. All fees are clearly stated in Central African CFA Franc (XAF) and are non-refundable unless otherwise stated.',
            ),

            _TermSection(
              title: '5. Prohibited Conduct',
              content: 'You agree not to:\n'
                  '• Use the service for any illegal purpose or in violation of any local, state, national, or international law.\n'
                  '• Post or transmit any content that is infringing, libelous, defamatory, obscene, pornographic, abusive, or otherwise explicit.\n'
                  '• Interfere with or damage the operation of the service, including through the use of viruses, cancel bots, Trojan horses, harmful code, flood pings, denial-of-service attacks, packet or IP spoofing, forged routing or electronic mail address information, or similar methods or technology.',
            ),

            _TermSection(
              title: '6. Limitation of Liability',
              content: 'To the fullest extent permitted by applicable law, Scout shall not be liable for any indirect, incidental, special, consequential, or punitive damages, or any loss of profits or revenues, whether incurred directly or indirectly, or any loss of data, use, goodwill, or other intangible losses.',
            ),

            _TermSection(
              title: '7. Governing Law',
              content: 'These Terms shall be governed by the laws of the Republic of Cameroon. Any disputes arising out of or relating to these Terms or the Services shall be resolved in the competent courts of Cameroon.',
            ),
            
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _TermSection extends StatelessWidget {
  final String title;
  final String content;

  const _TermSection({required this.title, required this.content});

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
