import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../authentication/domain/entities/user.dart';
import '../../../authentication/domain/repositories/auth_repository.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_event.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';

class EditProfilePage extends StatefulWidget {
  final VoidCallback onBack;

  const EditProfilePage({super.key, required this.onBack});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  bool _isSaving = false;
  String? _errorMessage;

  late UserEntity _user;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    _user = authState is AuthAuthenticatedState
        ? authState.user
        : UserEntity(
            id: '',
            name: '',
            email: '',
            role: UserRole.customer,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
    _nameController = TextEditingController(text: _user.name);
    
    // Strip +237 if present for display
    String phone = _user.phone ?? '';
    if (phone.startsWith('+237 ')) {
      phone = phone.substring(5); // Remove "+237 "
    } else if (phone.startsWith('+237')) {
      phone = phone.substring(4); // Remove "+237"
    }
    _phoneController = TextEditingController(text: phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final repo = sl<AuthRepository>();
    final result = await repo.updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : '+237 ${_phoneController.text.trim()}',
    );

    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() {
          _isSaving = false;
          _errorMessage = failure.message;
        });
      },
      (updatedUser) {
        setState(() => _isSaving = false);
        // Re-check auth so BLoC state reflects new name
        context.read<AuthBloc>().add(const AuthCheckStatusEvent());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: AppColors.success,
          ),
        );
        widget.onBack();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBack,
        ),
        title: Text('Edit Profile', style: AppTextStyles.headingSmall),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: Text(
              'Save',
              style: AppTextStyles.buttonSmall.copyWith(
                color: _isSaving ? AppColors.textTertiary : AppColors.accentTeal,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.primaryDark,
                      child: Text(
                        _user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'U',
                        style: AppTextStyles.displaySmall.copyWith(color: Colors.white),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.accentGold,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: Text(
                  _user.email,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Account type badge
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    _user.isAgent ? '🏠 Agent Account' : '🔑 Customer Account',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Form fields
              Text('Personal Information', style: AppTextStyles.headingSmall),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _nameController,
                label: 'Full Name',
                hint: 'e.g. Nkeng Patrick',
                prefixIcon: const Icon(Icons.person_outline_rounded),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Name is required';
                  if (v.trim().length < 2) return 'Name too short';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: 'e.g. 670 123 456',
                prefixText: '+237 ',
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v != null && v.trim().isNotEmpty) {
                    final digits = v.replaceAll(RegExp(r'\D'), '');
                    if (digits.length < 9) return 'Enter a valid Cameroon phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Email (read-only)
              AppTextField(
                controller: TextEditingController(text: _user.email),
                label: 'Email Address',
                hint: '',
                prefixIcon: const Icon(Icons.email_outlined),
                enabled: false,
                suffixIcon: const Icon(Icons.lock_outline_rounded),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              // Save button
              PrimaryButton(
                label: _isSaving ? 'Saving...' : 'Save Changes',
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Password reset
              Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.lock_reset_rounded, size: 18),
                  label: const Text('Change Password'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                  onPressed: () async {
                    final repo = sl<AuthRepository>();
                    await repo.sendPasswordResetEmail(_user.email);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Password reset email sent to ${_user.email}'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
