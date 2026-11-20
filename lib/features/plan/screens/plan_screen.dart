import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/plan.dart';
import '../../../core/models/plan_feature.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';

const _statuses = <String, String>{
  'active': 'Active',
  'discountinued': 'Discontinued',
};

const _billingTypes = <String, String>{
  'monthly': 'Monthly',
  'yearly': 'Yearly',
};

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planState = ref.watch(planStateProvider);
    final userAsync = ref.watch(currentUserProvider);
    final currentUser = userAsync.value;

    if (userAsync.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (currentUser == null || !AppColors.isAdmin(currentUser)) {
      return const _AccessDeniedScreen();
    }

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
                'Plan Management',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Add plan',
                  icon: const Icon(Icons.add, color: AppColors.textPrimary),
                  onPressed: () => _showCreateDialog(context, ref),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () =>
                      ref.read(planStateProvider.notifier).loadPlans(),
                ),
                const SizedBox(width: 8),
              ],
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: AppColors.divider),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                child: Row(
                  children: _statuses.entries.map((entry) {
                    final selected = planState.statusFilter == entry.key;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterChip(
                        label: entry.value,
                        selected: selected,
                        onTap: () => ref
                            .read(planStateProvider.notifier)
                            .loadPlans(status: entry.key),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              sliver: planState.when(
                data: (state) {
                  if (state.plans.isEmpty) {
                    return SliverToBoxAdapter(
                      child: _EmptyState(
                        status: _statuses[state.statusFilter] ?? state.statusFilter,
                        onCreate: () => _showCreateDialog(context, ref),
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final plan = state.plans[index];
                        return _PlanCard(
                          plan: plan,
                          onEdit: () => _showEditDialog(context, ref, plan),
                          onFeatures: () =>
                              _showFeaturesDialog(context, ref, plan),
                          onDelete: () =>
                              _confirmDelete(context, ref, plan),
                        );
                      },
                      childCount: state.plans.length,
                    ),
                  );
                },
                loading: () => const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (error, stack) => SliverFillRemaining(
                  child: _ErrorState(
                    message: uiErrorMessage(error),
                    onRetry: () =>
                        ref.read(planStateProvider.notifier).loadPlans(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _PlanFormDialog(),
    );
    if (created == true && context.mounted) {
      _snack(context, 'Plan created successfully', isError: false);
    }
  }

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    Plan plan,
  ) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _PlanEditDialog(plan: plan),
    );
    if (updated == true && context.mounted) {
      _snack(context, 'Plan updated successfully', isError: false);
    }
  }

  Future<void> _showFeaturesDialog(
    BuildContext context,
    WidgetRef ref,
    Plan plan,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => _PlanFeaturesDialog(plan: plan),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Plan plan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.ui02,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        title: const Text(
          'Delete plan',
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${plan.name}"? '
          'Plans used by a subscription cannot be deleted.',
          style: const TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 14,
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
              'Delete',
              style: TextStyle(color: AppColors.supportError),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(planStateProvider.notifier).deletePlan(plan.id);
      if (context.mounted) {
        _snack(context, 'Plan deleted successfully', isError: false);
      }
    } catch (e) {
      if (context.mounted) {
        _snack(context, uiErrorMessage(e), isError: true);
      }
    }
  }

  void _snack(BuildContext context, String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'IBM Plex Sans'),
        ),
        backgroundColor: isError
            ? AppColors.supportError
            : AppColors.supportSuccess,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  final Plan plan;
  final VoidCallback onEdit;
  final VoidCallback onFeatures;
  final VoidCallback onDelete;

  const _PlanCard({
    required this.plan,
    required this.onEdit,
    required this.onFeatures,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const Icon(
                  Icons.workspace_premium_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            plan.name,
                            style: const TextStyle(
                              fontFamily: 'IBM Plex Sans',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Tag(
                          label: plan.isActive
                              ? 'Active'
                              : 'Discontinued',
                          color: plan.isActive
                              ? AppColors.supportSuccess
                              : AppColors.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      plan.priceLabel,
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      plan.benefit.isEmpty ? '—' : plan.benefit,
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(
                label: _billingTypes[plan.planBillingType] ??
                    plan.planBillingType,
                color: AppColors.tagCool,
              ),
              _Tag(label: 'Plan #${plan.id}', color: AppColors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onFeatures,
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('Features'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Delete'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.supportError,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Create dialog
// ─────────────────────────────────────────────────────────────────────────────

class _PlanFormDialog extends ConsumerStatefulWidget {
  const _PlanFormDialog();

  @override
  ConsumerState<_PlanFormDialog> createState() => _PlanFormDialogState();
}

class _PlanFormDialogState extends ConsumerState<_PlanFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _benefitCtrl = TextEditingController();
  String _status = 'active';
  String _billingType = 'monthly';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _benefitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(planStateProvider.notifier)
          .createPlan(
            name: _nameCtrl.text.trim(),
            priceAmount: double.parse(_priceCtrl.text.trim()),
            benefit: _benefitCtrl.text.trim(),
            status: _status,
            planBillingType: _billingType,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DialogShell(
      title: 'New plan',
      subtitle: 'Create a subscription tier. Features can be attached next.',
      error: _error,
      formKey: _formKey,
      saving: _saving,
      onSave: _save,
      saveLabel: 'Create plan',
      children: [
        TextFormField(
          controller: _nameCtrl,
          maxLength: 50,
          decoration: _decoration('Plan name', 'e.g. Premium'),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.length < 3) return 'Minimum 3 characters';
            if (text.length > 50) return 'Maximum 50 characters';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _decoration('Price amount', 'e.g. 199.00'),
          validator: (v) {
            final n = double.tryParse(v?.trim() ?? '');
            if (n == null || n < 0) return 'Enter a valid price';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _benefitCtrl,
          maxLines: 3,
          maxLength: 300,
          decoration: _decoration(
            'Benefit',
            'What does this plan give the user?',
          ),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.length < 3) return 'Minimum 3 characters';
            return null;
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _billingType,
                decoration: _decoration('Billing', null),
                dropdownColor: AppColors.ui02,
                items: _billingTypes.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _billingType = v ?? 'monthly'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: _decoration('Status', null),
                dropdownColor: AppColors.ui02,
                items: _statuses.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? 'active'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Edit dialog
// ─────────────────────────────────────────────────────────────────────────────

class _PlanEditDialog extends ConsumerStatefulWidget {
  final Plan plan;
  const _PlanEditDialog({required this.plan});

  @override
  ConsumerState<_PlanEditDialog> createState() => _PlanEditDialogState();
}

class _PlanEditDialogState extends ConsumerState<_PlanEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceCtrl;
  late final TextEditingController _benefitCtrl;
  late String _status;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(
      text: widget.plan.priceAmount.toStringAsFixed(2),
    );
    _benefitCtrl = TextEditingController(text: widget.plan.benefit);
    _status = widget.plan.status;
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _benefitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(planStateProvider.notifier)
          .updatePlan(
            id: widget.plan.id,
            priceAmount: double.parse(_priceCtrl.text.trim()),
            benefit: _benefitCtrl.text.trim(),
            status: _status,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DialogShell(
      title: 'Edit ${widget.plan.name}',
      subtitle:
          'The backend only allows changing price, benefit and status. '
          'Name, billing period and currency are immutable.',
      error: _error,
      formKey: _formKey,
      saving: _saving,
      onSave: _save,
      saveLabel: 'Save changes',
      children: [
        TextFormField(
          controller: _priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _decoration('Price amount', null),
          validator: (v) {
            final n = double.tryParse(v?.trim() ?? '');
            if (n == null || n < 0) return 'Enter a valid price';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _benefitCtrl,
          maxLines: 3,
          maxLength: 300,
          decoration: _decoration('Benefit', null),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.length < 3) return 'Minimum 3 characters';
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _status,
          decoration: _decoration('Status', null),
          dropdownColor: AppColors.ui02,
          items: _statuses.entries
              .map(
                (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
              )
              .toList(),
          onChanged: (v) => setState(() => _status = v ?? 'active'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Plan features dialog
// ─────────────────────────────────────────────────────────────────────────────

class _PlanFeaturesDialog extends ConsumerStatefulWidget {
  final Plan plan;
  const _PlanFeaturesDialog({required this.plan});

  @override
  ConsumerState<_PlanFeaturesDialog> createState() =>
      _PlanFeaturesDialogState();
}

class _PlanFeaturesDialogState extends ConsumerState<_PlanFeaturesDialog> {
  final _limitCtrl = TextEditingController(text: '1000');
  int? _featureId;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final featureId = _featureId;
    final limit = int.tryParse(_limitCtrl.text.trim());
    if (featureId == null) {
      setState(() => _error = 'Choose a feature first.');
      return;
    }
    if (limit == null || limit <= 0) {
      setState(() => _error = 'Enter a positive usage limit.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(planStateProvider.notifier)
          .addFeatureToPlan(
            planId: widget.plan.id,
            featureId: featureId,
            usageLimit: limit,
          );
      if (mounted) setState(() => _featureId = null);
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(int planFeatureId) async {
    setState(() => _saving = true);
    try {
      await ref
          .read(planStateProvider.notifier)
          .removeFeatureFromPlan(planFeatureId);
    } catch (e) {
      if (mounted) setState(() => _error = uiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(planFeaturesProvider);
    final featuresAsync = ref.watch(featuresProvider);

    PlanWithFeatures? group;
    for (final g in groupsAsync.value ?? const <PlanWithFeatures>[]) {
      if (g.planId == widget.plan.id) {
        group = g;
        break;
      }
    }
    final linked = group?.features ?? const <PlanFeatureDetail>[];
    final linkedIds = linked.map((f) => f.id).toSet();
    final available = (featuresAsync.value ?? const [])
        .where((f) => !linkedIds.contains(f.id))
        .toList();

    return Dialog(
      backgroundColor: AppColors.ui02,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Features · ${widget.plan.name}',
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Each attachment carries its own usage limit for this plan.',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                _InlineError(message: _error ?? ''),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: groupsAsync.isLoading || featuresAsync.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (linked.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.ui01,
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(
                                    color: AppColors.divider,
                                  ),
                                ),
                                child: const Text(
                                  'No features attached to this plan yet.',
                                  style: TextStyle(
                                    fontFamily: 'IBM Plex Sans',
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            else
                              ...linked.map(
                                (f) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.ui01,
                                    borderRadius: BorderRadius.circular(2),
                                    border: Border.all(
                                      color: AppColors.divider,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              f.name,
                                              style: const TextStyle(
                                                fontFamily: 'IBM Plex Sans',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              f.quantityLabel,
                                              style: const TextStyle(
                                                fontFamily: 'IBM Plex Sans',
                                                fontSize: 12,
                                                color:
                                                    AppColors.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Remove from plan',
                                        onPressed: _saving
                                            ? null
                                            : () => _remove(f.planFeatureId),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 20,
                                          color: AppColors.supportError,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 16),
                            const Divider(
                              height: 1,
                              color: AppColors.divider,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'ATTACH A FEATURE',
                              style: TextStyle(
                                fontFamily: 'IBM Plex Sans',
                                fontSize: 11,
                                letterSpacing: 0.8,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (available.isEmpty)
                              const Text(
                                'Every feature is already attached to this plan.',
                                style: TextStyle(
                                  fontFamily: 'IBM Plex Sans',
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: DropdownButtonFormField<int>(
                                      initialValue: _featureId,
                                      decoration: _decoration(
                                        'Feature',
                                        null,
                                      ),
                                      dropdownColor: AppColors.ui02,
                                      items: available
                                          .map(
                                            (f) => DropdownMenuItem(
                                              value: f.id,
                                              child: Text(f.name),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (v) =>
                                          setState(() => _featureId = v),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: _limitCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: _decoration(
                                        'Usage limit',
                                        'e.g. 1000',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed: _saving ? null : _add,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(2),
                                          ),
                                        ),
                                      ),
                                      child: const Text('Attach'),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable dialog shell
// ─────────────────────────────────────────────────────────────────────────────

class _DialogShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? error;
  final GlobalKey<FormState> formKey;
  final bool saving;
  final VoidCallback onSave;
  final String saveLabel;
  final List<Widget> children;

  const _DialogShell({
    required this.title,
    required this.subtitle,
    required this.error,
    required this.formKey,
    required this.saving,
    required this.onSave,
    required this.saveLabel,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.ui02,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'IBM Plex Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'IBM Plex Sans',
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (error != null) ...[
                    _InlineError(message: error ?? ''),
                    const SizedBox(height: 16),
                  ],
                  ...children,
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: saving ? null : () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: saving ? null : onSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                        ),
                        child: saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(saveLabel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared bits
// ─────────────────────────────────────────────────────────────────────────────

InputDecoration _decoration(String label, String? hint) => InputDecoration(
  labelText: label,
  hintText: hint,
  filled: true,
  fillColor: AppColors.ui01,
  border: const OutlineInputBorder(),
  enabledBorder: const OutlineInputBorder(
    borderSide: BorderSide(color: AppColors.divider),
  ),
  focusedBorder: const OutlineInputBorder(
    borderSide: BorderSide(color: AppColors.primary),
  ),
);

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.ui01,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  const _InlineError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.supportError.withValues(alpha: 0.1),
        border: const Border(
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

class _EmptyState extends StatelessWidget {
  final String status;
  final VoidCallback onCreate;
  const _EmptyState({required this.status, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: 64,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No $status plans',
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create a plan to start selling access.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onCreate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Add Plan',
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
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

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
            'Failed to load plans',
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

class _AccessDeniedScreen extends StatelessWidget {
  const _AccessDeniedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 64,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(height: 24),
              const Text(
                'Access Denied',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Plan management is restricted to administrators.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.discover),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Go to Discover',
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
      ),
    );
  }
}
