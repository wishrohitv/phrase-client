import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../../shared/widgets/agent_chat_panel.dart';

class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = GoRouterState.of(context).uri.toString();
    final chatOpen = ref.watch(agentChatOpenProvider);
    final userAsync = ref.watch(currentUserProvider);
    final currentUser = userAsync.value;
    final isAdmin = currentUser?.role.toLowerCase() == 'admin';

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: Column(
        children: [
          // ── Top nav bar ─────────────────────────────────────────────────
          _TopNavBar(
            searchController: _searchController,
            activeRoute: route,
            isAdmin: isAdmin,
          ),

          // ── Main area: content + optional chat sidebar ──────────────────
          Expanded(
            child: Row(
              children: [
                // Page content always fills remaining width
                Expanded(child: widget.child),

                // Slide-in panel — AnimatedSize handles the width animation
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOut,
                  child: chatOpen
                      ? const AgentChatPanel()
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top navigation bar
// ─────────────────────────────────────────────────────────────────────────────
class _TopNavBar extends ConsumerWidget {
  final TextEditingController searchController;
  final String activeRoute;
  final bool isAdmin;

  const _TopNavBar({
    required this.searchController,
    required this.activeRoute,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatOpen = ref.watch(agentChatOpenProvider);

    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.navBarBg,
        border: Border(
          bottom: BorderSide(color: AppColors.navBarBorder, width: 1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Row(
          children: [
            // ── Brand ───────────────────────────────────────────────────────
            const Text(
              'Phrase',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(width: 32),

            // ── Nav links ───────────────────────────────────────────────────
            _NavLink(
              label: 'Movies',
              active:
                  activeRoute == AppRoutes.discover &&
                  ref.watch(discoverFeatureTypeProvider) == 'movie',
              onTap: () {
                ref.read(discoverFeatureTypeProvider.notifier).state = 'movie';
                context.go(AppRoutes.discover);
              },
            ),
            const SizedBox(width: 24),
            _NavLink(
              label: 'Series',
              active:
                  activeRoute == AppRoutes.discover &&
                  ref.watch(discoverFeatureTypeProvider) == 'tvshow',
              onTap: () {
                ref.read(discoverFeatureTypeProvider.notifier).state = 'tvshow';
                context.go(AppRoutes.discover);
              },
            ),
            const SizedBox(width: 24),
            _NavLink(
              label: 'Library',
              active: activeRoute == AppRoutes.deck,
              onTap: () => context.go(AppRoutes.deck),
            ),
            const SizedBox(width: 24),
            _NavLink(
              label: 'Progress',
              active: false,
              onTap: () => _comingSoon(context, 'Progress tracking'),
            ),

            // ── Admin links (only show for admins) ─────────────────────────────
            if (isAdmin) ...[
              const SizedBox(width: 24),
              _NavLink(
                label: 'Features',
                active: activeRoute == AppRoutes.feature,
                onTap: () => context.go(AppRoutes.feature),
              ),
              const SizedBox(width: 24),
              _NavLink(
                label: 'Plans',
                active: activeRoute == AppRoutes.plan,
                onTap: () => context.go(AppRoutes.plan),
              ),
            ],

            const Spacer(),

            // ── Search ──────────────────────────────────────────────────────
            SizedBox(
              width: 220,
              height: 36,
              child: TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _submitSearch(context, ref),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontFamily: 'IBM Plex Sans',
                ),
                decoration: InputDecoration(
                  hintText: 'Search titles...',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: AppColors.ui02,
                  border: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.ui04),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.ui04),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  suffixIcon: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () => _submitSearch(context, ref),
                    icon: const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  isDense: true,
                ),
              ),
            ),

            const SizedBox(width: 12),

            // ── AI chat toggle ───────────────────────────────────────────────
            Tooltip(
              message: chatOpen ? 'Close assistant' : 'Ask AI assistant',
              child: Material(
                color: chatOpen
                    ? AppColors.primary.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () => ref.read(agentChatOpenProvider.notifier).state =
                      !chatOpen,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      chatOpen
                          ? Icons.auto_awesome
                          : Icons.auto_awesome_outlined,
                      size: 20,
                      color: chatOpen
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 4),
            _IconNavBtn(
              icon: Icons.notifications_outlined,
              onTap: () => _comingSoon(context, 'Notifications'),
            ),
            const SizedBox(width: 4),
            _ProfileBtn(),
          ],
        ),
      ),
    );
  }

  void _submitSearch(BuildContext context, WidgetRef ref) {
    final query = searchController.text.trim();
    ref.read(searchQueryProvider.notifier).state = query;
    ref.read(searchTypeProvider.notifier).state = null;
    ref.read(searchYearProvider.notifier).state = null;
    context.go(AppRoutes.search);
  }

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature is coming soon.',
          style: const TextStyle(fontFamily: 'IBM Plex Sans'),
        ),
        backgroundColor: AppColors.ui03,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared sub-widgets
// ─────────────────────────────────────────────────────────────────────────────
class _NavLink extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: active
            ? const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.primary, width: 2),
                ),
              )
            : null,
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 14,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _IconNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _IconNavBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 22, color: AppColors.onSurfaceVariant),
        ),
      ),
    );
  }
}

// Profile button — navigates to profile screen
class _ProfileBtn extends ConsumerWidget {
  const _ProfileBtn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Tooltip(
      message: 'Profile',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push(AppRoutes.profile),
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(
              Icons.person_outline,
              size: 22,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
