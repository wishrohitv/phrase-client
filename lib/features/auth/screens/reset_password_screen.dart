import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';
import '../widgets/auth_logo.dart';
import '../widgets/auth_text_field.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  bool _obscure = true;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (!_emailFormKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .requestPasswordReset(_emailCtrl.text.trim());
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _info =
            'If an account exists for ${_emailCtrl.text.trim()}, a 6-digit '
            'reset code is on its way.';
      });
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!_resetFormKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .verifyPasswordReset(
            email: _emailCtrl.text.trim(),
            otp: int.parse(_otpCtrl.text.trim()),
            password: _passwordCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password updated. Sign in with your new password.',
            style: TextStyle(fontFamily: 'IBM Plex Sans'),
          ),
          backgroundColor: AppColors.supportSuccess,
        ),
      );
      if (mounted) context.go(AppRoutes.login);
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: Stack(
          children: [
            const Positioned(
              top: -50,
              left: -50,
              child: FloatingOrb(size: 250, opacity: 0.06),
            ),
            const Positioned(
              bottom: -80,
              right: -80,
              child: FloatingOrb(size: 300, opacity: 0.04),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AuthLogo(),
                      const SizedBox(height: 40),
                      Text(
                        _codeSent ? 'Set a new password' : 'Reset password',
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 28,
                          fontWeight: FontWeight.w300,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _codeSent
                            ? 'Enter the code we emailed you, then choose a new '
                                  'password.'
                            : 'We will email you a 6-digit code to verify your '
                                  'account.',
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),

                      if (_error != null) ...[
                        _Banner(message: _error ?? '', isError: true),
                        const SizedBox(height: 16),
                      ],
                      if (_info != null) ...[
                        _Banner(message: _info ?? '', isError: false),
                        const SizedBox(height: 16),
                      ],

                      if (!_codeSent)
                        Form(
                          key: _emailFormKey,
                          child: Column(
                            children: [
                              AuthTextField(
                                controller: _emailCtrl,
                                label: 'Email address',
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                validator: (v) {
                                  final text = v?.trim() ?? '';
                                  if (text.length < 3 || !text.contains('@')) {
                                    return 'Enter a valid email';
                                  }
                                  if (text.length > 40) {
                                    return 'Email must be 40 characters or fewer';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              _PrimaryButton(
                                loading: _loading,
                                label: 'Send reset code',
                                onPressed: _requestCode,
                              ),
                            ],
                          ),
                        )
                      else
                        Form(
                          key: _resetFormKey,
                          child: Column(
                            children: [
                              AuthTextField(
                                controller: _otpCtrl,
                                label: '6-digit code',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final value = v?.trim() ?? '';
                                  if (value.length != 6 ||
                                      int.tryParse(value) == null) {
                                    return 'Enter the 6-digit code';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AuthTextField(
                                controller: _passwordCtrl,
                                label: 'New password',
                                obscureText: _obscure,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    size: 18,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                ),
                                validator: (v) {
                                  if (v == null || v.length < 8) {
                                    return 'Password must be at least 8 '
                                        'characters';
                                  }
                                  if (v.length > 20) {
                                    return 'Password must be 20 characters or '
                                        'fewer';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AuthTextField(
                                controller: _confirmCtrl,
                                label: 'Confirm new password',
                                obscureText: _obscure,
                                validator: (v) {
                                  if (v != _passwordCtrl.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              _PrimaryButton(
                                loading: _loading,
                                label: 'Update password',
                                onPressed: _resetPassword,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _loading
                                    ? null
                                    : () => setState(() {
                                        _codeSent = false;
                                        _info = null;
                                        _error = null;
                                      }),
                                child: const Text('Use a different email'),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Remembered it? ',
                            style: TextStyle(
                              fontFamily: 'IBM Plex Sans',
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go(AppRoutes.login),
                            child: const Text(
                              'Sign in',
                              style: TextStyle(
                                fontFamily: 'IBM Plex Sans',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final bool loading;
  final String label;
  final VoidCallback onPressed;

  const _PrimaryButton({
    required this.loading,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String message;
  final bool isError;

  const _Banner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.supportError : AppColors.supportSuccess;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 13,
          height: 1.4,
          color: color,
        ),
      ),
    );
  }
}
