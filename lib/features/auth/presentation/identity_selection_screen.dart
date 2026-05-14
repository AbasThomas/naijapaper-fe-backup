import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';

class IdentitySelectionScreen extends StatelessWidget {
  const IdentitySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, size: 64, color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                'Who is studying today?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Multiple accounts associated with this phone number were found.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              _IdentityCard(
                name: 'Abas Thomas',
                role: 'Student',
                subtitle: 'SS3 • Science',
                onTap: () => context.go('/dashboard'),
              ),
              const SizedBox(height: 16),
              _IdentityCard(
                name: 'Thomas (Parent)',
                role: 'Parent',
                subtitle: 'Monitoring 1 student',
                onTap: () => context.go('/parent/123'),
              ),
              const SizedBox(height: 16),
              _IdentityCard(
                name: 'Legacy High School',
                role: 'Admin',
                subtitle: 'Institution Account',
                onTap: () => context.go('/admin'),
              ),
              
              const Spacer(),
              
              AppButton(
                text: 'Add Another Account',
                isOutlined: true,
                onPressed: () => context.go('/auth/signup'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go('/auth/login'),
                child: const Text('Not you? Switch phone number'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  final String name;
  final String role;
  final String subtitle;
  final VoidCallback onTap;

  const _IdentityCard({
    required this.name,
    required this.role,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: HugeIcon(
                    icon: role == 'Parent'
                        ? HugeIcons.strokeRoundedUserGroup02
                        : (role == 'Admin' ? HugeIcons.strokeRoundedBuilding01 : HugeIcons.strokeRoundedUser),
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
