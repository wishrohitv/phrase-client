import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/languages.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_logo.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;
  String _nativeLanguage = 'en';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    var signedIn = false;
    try {
      await ref
          .read(authProvider.notifier)
          .register(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
            nativeLanguage: _nativeLanguage,
          );
      signedIn = true;
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (signedIn && mounted) context.go(AppRoutes.discover);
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
            // Floating orbs
            const Positioned(
              top: -80,
              right: -60,
              child: FloatingOrb(size: 280, opacity: 0.05),
            ),
            const Positioned(
              bottom: -100,
              left: -70,
              child: FloatingOrb(size: 320, opacity: 0.04),
            ),
            // Content
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AuthLogo(),
                        const SizedBox(height: 40),

                        // ── Heading ──────────────────────────────────────────────
                        const Text(
                          'Create account',
                          style: TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Start learning phrases from films and shows.',
                          style: TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 14,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ── Error banner ─────────────────────────────────────────
                        if (_error != null) ...[
                          _ErrorBanner(message: _error ?? ''),
                          const SizedBox(height: 16),
                        ],

                        // ── Fields ───────────────────────────────────────────────
                        AuthTextField(
                          controller: _nameCtrl,
                          label: 'Name (optional)',
                          keyboardType: TextInputType.name,
                          autofillHints: const [AutofillHints.name],
                          validator: (v) {
                            if (v != null && v.length > 20) {
                              return 'Name must be 20 characters or fewer';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _emailCtrl,
                          label: 'Email address',
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: (v) {
                            if (v == null || v.trim().length < 3) {
                              return 'Enter a valid email';
                            }
                            if (v.trim().length > 30) {
                              return 'Email must be 30 characters or fewer';
                            }
                            if (!v.contains('@')) return 'Enter a valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _nativeLanguage,
                          isExpanded: true,
                          dropdownColor: AppColors.ui02,
                          style: const TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Native language',
                            helperText:
                                'Phrases and explanations will be written in '
                                'this language.',
                            helperMaxLines: 2,
                            labelStyle: const TextStyle(
                              fontFamily: 'IBM Plex Sans',
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                            ),
                            filled: true,
                            fillColor: AppColors.ui02,
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                              borderSide: BorderSide(
                                color: AppColors.ui03,
                                width: 1,
                              ),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                              borderSide: BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            isDense: true,
                            helperStyle: const TextStyle(
                              fontFamily: 'IBM Plex Sans',
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          items: kLanguages
                              .map(
                                (lang) => DropdownMenuItem(
                                  value: lang.code,
                                  child: Text(lang.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _nativeLanguage = v ?? 'en'),
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _passwordCtrl,
                          label: 'Password',
                          obscureText: _obscure,
                          autofillHints: const [AutofillHints.newPassword],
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
                              return 'Minimum 8 characters';
                            }
                            if (v.length > 20) return 'Maximum 20 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _confirmCtrl,
                          label: 'Confirm password',
                          obscureText: _obscureConfirm,
                          autofillHints: const [AutofillHints.newPassword],
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 18,
                              color: AppColors.onSurfaceVariant,
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                          ),
                          validator: (v) {
                            if (v != _passwordCtrl.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _submit(),
                        ),

                        const SizedBox(height: 24),

                        // ── Submit ───────────────────────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.primary
                                  .withValues(alpha: 0.5),
                              elevation: 0,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(2),
                                ),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Create account',
                                    style: TextStyle(
                                      fontFamily: 'IBM Plex Sans',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Login link ───────────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.supportError.withValues(alpha: 0.1),
        border: Border(
          left: BorderSide(color: AppColors.supportError, width: 3),
        ),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 13,
          color: AppColors.supportError,
        ),
      ),
    );
  }
}
