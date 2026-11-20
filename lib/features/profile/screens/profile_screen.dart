import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/languages.dart';
import '../../../core/models/plan_feature.dart';
import '../../../core/models/subscription.dart';
import '../../../core/models/user.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.ui01,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.discover),
              ),
              title: const Text(
                'Profile',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () => ref.invalidate(currentUserProvider),
                ),
                const SizedBox(width: 8),
              ],
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: AppColors.divider),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: userAsync.when(
                data: (user) {
                  if (user == null) return _loggedOut(context);
                  return SliverList(
                    delegate: SliverChildListDelegate([
                      _UserCard(user: user),
                      const SizedBox(height: 16),
                      _AccountCard(user: user),
                      const SizedBox(height: 16),
                      _SubscriptionCard(user: user),
                      const SizedBox(height: 16),
                      _QuickActions(),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _handleLogout(context, ref),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.supportError,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(2),
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text(
                            'Sign Out',
                            style: TextStyle(
                              fontFamily: 'IBM Plex Sans',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ]),
                  );
                },
                loading: () => const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (error, stack) => SliverFillRemaining(
                  child: _ProfileError(
                    message: uiErrorMessage(error),
                    onRetry: () => ref.invalidate(currentUserProvider),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loggedOut(BuildContext context) {
    return SliverToBoxAdapter(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_outline,
              size: 64,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text(
              'Not logged in',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.login),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Sign In',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.ui02,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        title: const Text(
          'Sign Out',
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out? This will also revoke the '
          'refresh token on the server.',
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.supportError.withValues(alpha: 0.1),
            ),
            child: const Text(
              'Sign Out',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.supportError,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) context.go(AppRoutes.login);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// User header
// ─────────────────────────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  final User user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return _ProfileCard(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.initials,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.displayName,
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              _Pill(label: user.role.toUpperCase(), color: AppColors.primary),
              if (user.isVerified)
                const _Pill(
                  label: 'VERIFIED',
                  color: AppColors.supportSuccess,
                )
              else
                const _Pill(
                  label: 'UNVERIFIED',
                  color: AppColors.supportWarning,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Account details
// ─────────────────────────────────────────────────────────────────────────────

class _AccountCard extends ConsumerWidget {
  final User user;
  const _AccountCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final createdAt = user.createdAt;
    return _ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account Details',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _DetailRow(
            label: 'Provider',
            value: _capitalize(user.provider ?? 'email'),
          ),
          const Divider(height: 24, color: AppColors.divider),
          _DetailRow(
            label: 'Native language',
            value: languageByCode(user.nativeLanguage).label,
          ),
          const Divider(height: 24, color: AppColors.divider),
          _DetailRow(
            label: 'Account status',
            value: _capitalize(user.accountStatus ?? 'active'),
          ),
          const Divider(height: 24, color: AppColors.divider),
          _DetailRow(
            label: 'Email verified',
            value: user.isVerified ? 'Yes' : 'No',
            trailing: user.isVerified
                ? null
                : TextButton(
                    onPressed: () =>
                        _showVerifyDialog(context, ref, user.email),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Verify',
                      style: TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
          const Divider(height: 24, color: AppColors.divider),
          _DetailRow(
            label: 'Member since',
            value: createdAt == null
                ? 'Unknown'
                : DateFormat.yMMMd().format(createdAt.toLocal()),
          ),
        ],
      ),
    );
  }

  Future<void> _showVerifyDialog(
    BuildContext context,
    WidgetRef ref,
    String email,
  ) async {
    final verified = await showDialog<bool>(
      context: context,
      builder: (_) => _VerifyEmailDialog(email: email),
    );
    if (verified == true && context.mounted) {
      ref.invalidate(currentUserProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email verified successfully.',
            style: TextStyle(fontFamily: 'IBM Plex Sans'),
          ),
          backgroundColor: AppColors.supportSuccess,
        ),
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Subscriptions
// ─────────────────────────────────────────────────────────────────────────────

class _SubscriptionCard extends ConsumerWidget {
  final User user;
  const _SubscriptionCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subsAsync = ref.watch(userSubscriptionsProvider);
    final pricing = ref.watch(pricingProvider).value ?? const [];

    PlanWithFeatures? planFor(int planId) {
      for (final plan in pricing) {
        if (plan.planId == planId) return plan;
      }
      return null;
    }

    return _ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Subscription',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go(AppRoutes.pricing),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text(
                  'View plans',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          subsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.ui02,
                minHeight: 2,
              ),
            ),
            error: (error, stack) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  uiErrorMessage(error),
                  style: const TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 12,
                    color: AppColors.supportError,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => ref.invalidate(userSubscriptionsProvider),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text('Retry'),
                ),
              ],
            ),
            data: (subs) {
              if (subs.isEmpty) {
                return _FreePlanTile(onUpgrade: () {
                  context.go(AppRoutes.pricing);
                });
              }
              return Column(
                children: [
                  for (final sub in subs) ...[
                    _SubscriptionTile(
                      subscription: sub,
                      plan: planFor(sub.planId),
                    ),
                    if (sub != subs.last)
                      const Divider(height: 20, color: AppColors.divider),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  final Subscription subscription;
  final PlanWithFeatures? plan;

  const _SubscriptionTile({required this.subscription, this.plan});

  @override
  Widget build(BuildContext context) {
    final end = subscription.currentPeriodEnd;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ui02,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (subscription.isActive
                      ? AppColors.supportSuccess
                      : AppColors.onSurfaceVariant)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Icon(
              Icons.star_outline,
              color: subscription.isActive
                  ? AppColors.supportSuccess
                  : AppColors.onSurfaceVariant,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan?.name ?? 'Plan #${subscription.planId}',
                  style: const TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    subscription.statusLabel,
                    if (plan != null) plan!.priceLabel,
                    if (end != null)
                      'renews ${DateFormat.yMMMd().format(end.toLocal())}',
                    if (subscription.cancelAtPeriodEnd) 'cancels at period end',
                  ].join(' · '),
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 11,
                    color: subscription.isActive
                        ? AppColors.supportSuccess
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FreePlanTile extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _FreePlanTile({required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ui02,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
            child: const Icon(
              Icons.lock_outline,
              color: AppColors.onSurfaceVariant,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No active subscription',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Chat and phrase extraction need a plan.',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onUpgrade,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 32),
            ),
            child: const Text(
              'Upgrade',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick actions
// ─────────────────────────────────────────────────────────────────────────────

class _QuickActions extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final isAdmin = user?.role.toLowerCase() == 'admin';

    return _ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _ActionTile(
            icon: Icons.chat_bubble_outline,
            label: 'Chat history',
            onTap: () => context.push(AppRoutes.chatHistory),
          ),
          const Divider(height: 20, color: AppColors.divider),
          _ActionTile(
            icon: Icons.style_outlined,
            label: 'My deck',
            onTap: () => context.go(AppRoutes.deck),
          ),
          const Divider(height: 20, color: AppColors.divider),
          _ActionTile(
            icon: Icons.sell_outlined,
            label: 'Plans & pricing',
            onTap: () => context.go(AppRoutes.pricing),
          ),
          if (isAdmin) ...[
            const Divider(height: 20, color: AppColors.divider),
            _ActionTile(
              icon: Icons.extension_outlined,
              label: 'Manage features',
              onTap: () => context.go(AppRoutes.feature),
            ),
            const Divider(height: 20, color: AppColors.divider),
            _ActionTile(
              icon: Icons.workspace_premium_outlined,
              label: 'Manage plans',
              onTap: () => context.go(AppRoutes.plan),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Email verification dialog
// ─────────────────────────────────────────────────────────────────────────────

class _VerifyEmailDialog extends ConsumerStatefulWidget {
  final String email;
  const _VerifyEmailDialog({required this.email});

  @override
  ConsumerState<_VerifyEmailDialog> createState() => _VerifyEmailDialogState();
}

class _VerifyEmailDialogState extends ConsumerState<_VerifyEmailDialog> {
  final _otpCtrl = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).generateOtp(widget.email);
      if (mounted) setState(() => _codeSent = true);
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify() async {
    final code = int.tryParse(_otpCtrl.text.trim());
    if (code == null || _otpCtrl.text.trim().length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).validateOtp(widget.email, code);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.ui02,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      title: const Text(
        'Verify your email',
        style: TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _codeSent
                  ? 'Enter the 6-digit code sent to ${widget.email}.'
                  : 'We will email a 6-digit verification code to '
                        '${widget.email}.',
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(
                _error ?? '',
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 12,
                  color: AppColors.supportError,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_codeSent)
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 18,
                  letterSpacing: 6,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  labelText: 'Verification code',
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.ui01,
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _loading
              ? null
              : (_codeSent ? _verify : _sendCode),
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_codeSent ? 'Verify' : 'Send code'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared bits
// ─────────────────────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final Widget child;
  const _ProfileCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: child,
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _DetailRow({
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        if (trailing != null) ...[
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          trailing ?? const SizedBox.shrink(),
        ] else
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: color,
        ),
      ),
    );
  }
}

class _ProfileError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ProfileError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: AppColors.supportError,
          ),
          const SizedBox(height: 16),
          const Text(
            'Failed to load profile',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return '${value[0].toUpperCase()}${value.substring(1)}';
}
