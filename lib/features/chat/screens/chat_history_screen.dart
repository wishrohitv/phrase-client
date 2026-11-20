import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/auth_tokens.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';

class ChatHistoryScreen extends ConsumerStatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  ConsumerState<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends ConsumerState<ChatHistoryScreen> {
  String? _deletingUid;

  Future<void> _deleteChat(ChatSession session) async {
    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.ui02,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text(
          'Delete conversation',
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${session.title ?? 'Untitled'}"? This action cannot be undone.',
          style: const TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.supportError.withValues(alpha: 0.1),
            ),
            child: const Text(
              'Delete',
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

    if (confirmed != true) return;

    setState(() => _deletingUid = session.uid);

    try {
      await ref.read(agentChatProvider.notifier).deleteChat(session.uid);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Conversation deleted',
              style: TextStyle(fontFamily: 'IBM Plex Sans'),
            ),
            backgroundColor: AppColors.supportSuccess,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to delete: ${uiErrorMessage(e)}',
              style: const TextStyle(fontFamily: 'IBM Plex Sans'),
            ),
            backgroundColor: AppColors.supportError,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _deletingUid = null);
      }
    }
  }

  Future<void> _loadChat(ChatSession session) async {
    // Open the panel first so loading / error states are visible in place.
    ref.read(agentChatOpenProvider.notifier).state = true;
    try {
      await ref.read(agentChatProvider.notifier).loadChat(session.uid);
    } catch (_) {
      // The chat panel renders the error and a retry button.
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.discover);
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(chatHistoryProvider);
    final notifier = ref.read(chatHistoryProvider.notifier);

    Widget content;
    if (history.isLoading && history.chats.isEmpty) {
      content = const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    } else if (history.error != null && history.chats.isEmpty) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                'Failed to load chat history',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                history.error ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: notifier.refresh,
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (history.chats.isEmpty) {
      content = const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Color(0x4DBEBEBE),
            ),
            SizedBox(height: 16),
            Text(
              'No chat history yet',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Start a conversation with Phrase Assistant',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    } else {
      content = ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: history.chats.length + (history.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i == history.chats.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: history.isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : TextButton(
                        onPressed: notifier.loadMore,
                        child: const Text(
                          'Load older conversations',
                          style: TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
            );
          }
          final session = history.chats[i];
          return _ChatHistoryCard(
            session: session,
            isDeleting: _deletingUid == session.uid,
            onTap: () => _loadChat(session),
            onDelete: () => _deleteChat(session),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(
                  color: AppColors.ui01,
                  border: Border(
                    bottom: BorderSide(color: AppColors.divider, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.discover),
                    ),
                    const Expanded(
                      child: Text(
                        'Chat History',
                        style: TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(
                        Icons.refresh,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: notifier.refresh,
                    ),
                  ],
                ),
              ),
            ),
            if (history.error != null && history.chats.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: AppColors.supportError.withValues(alpha: 0.12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        history.error ?? '',
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 12,
                          color: AppColors.supportError,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: notifier.refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Chat history card
// ─────────────────────────────────────────────────────────────────────────────
class _ChatHistoryCard extends StatelessWidget {
  final ChatSession session;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ChatHistoryCard({
    required this.session,
    required this.isDeleting,
    required this.onTap,
    required this.onDelete,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return DateFormat.jm().format(date); // e.g., "3:45 PM"
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return DateFormat.E().format(date); // e.g., "Mon"
    } else {
      return DateFormat.MMMd().format(date); // e.g., "Jan 15"
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ui01,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: isDeleting ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Chat icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),

              // Title and date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.title ?? 'Untitled conversation',
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (session.updatedAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(session.updatedAt),
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Delete button
              if (isDeleting)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
                  onPressed: onDelete,
                  tooltip: 'Delete conversation',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
