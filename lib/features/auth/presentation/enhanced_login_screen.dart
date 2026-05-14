import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/country_selector.dart';
import '../data/auth_repository.dart';

/// Enhanced LoginScreen with email/phone toggle and country selector
class EnhancedLoginScreen extends ConsumerStatefulWidget {
  const EnhancedLoginScreen({super.key});

  @override
  ConsumerState<EnhancedLoginScreen> createState() => _EnhancedLoginScreenState();
}

class _EnhancedLoginScreenState extends ConsumerState<EnhancedLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  bool _isLoading = false;
  bool _isPhoneMode = true; // true = phone, false = email
  Country _selectedCountry = countries.first; // Default to Nigeria

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isPhoneMode = !_isPhoneMode;
      _identifierController.clear();
    });
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final identifier = _isPhoneMode
          ? '${_selectedCountry.dialCode}${_identifierController.text}'
          : _identifierController.text;

      await authRepo.sendOtp(
        identifier: identifier,
        type: _isPhoneMode ? 'phone' : 'email',
      );

      if (!mounted) return;
      context.push('/auth/verify-otp', extra: {
        'identifier': identifier,
        'type': _isPhoneMode ? 'phone' : 'email',
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      final GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) {
        // User cancelled
        setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (idToken == null) {
        throw Exception('Failed to get Google ID token');
      }

      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.googleSignIn(idToken);

      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google Sign-In failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log In'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Lottie Animation
                SizedBox(
                  height: 200,
                  child: Lottie.asset(
                    'assets/animations/login.json',
                    fit: BoxFit.contain,
                    repeat: true,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(0.15),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.login,
                          size: 80,
                          color: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),
                Text(
                  'Welcome Back',
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isPhoneMode
                      ? 'Enter your phone number to continue'
                      : 'Enter your email to continue',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Toggle between phone and email
                Row(
                  children: [
                    Expanded(
                      child: _ModeButton(
                        label: 'Phone',
                        icon: Icons.phone_outlined,
                        isSelected: _isPhoneMode,
                        onTap: () {
                          if (!_isPhoneMode) _toggleMode();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ModeButton(
                        label: 'Email',
                        icon: Icons.email_outlined,
                        isSelected: !_isPhoneMode,
                        onTap: () {
                          if (_isPhoneMode) _toggleMode();
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Phone or Email input
                if (_isPhoneMode)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Country selector
                      CountrySelectorButton(
                        selectedCountry: _selectedCountry,
                        onCountrySelected: (country) {
                          setState(() => _selectedCountry = country);
                        },
                      ),
                      const SizedBox(width: 12),
                      // Phone number input
                      Expanded(
                        child: TextFormField(
                          controller: _identifierController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            hintText: '801 234 5678',
                            prefixIcon: Icon(
                              Icons.phone_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          validator: Validators.validatePhone,
                        ),
                      ),
                    ],
                  )
                else
                  TextFormField(
                    controller: _identifierController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'you@example.com',
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    validator: Validators.validateEmail,
                  ),

                const SizedBox(height: 24),

                // Get OTP button
                AppButton(
                  text: 'Get OTP',
                  onPressed: _sendOtp,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 24),

                // Divider
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 24),

                // Google Sign-In
                AppButton(
                  text: 'Continue with Google',
                  onPressed: _googleSignIn,
                  isOutlined: true,
                ),

                const SizedBox(height: 32),

                // Sign up link
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/auth/signup'),
                    child: const Text("Don't have an account? Sign Up"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mode selection button (Phone/Email)
class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});
