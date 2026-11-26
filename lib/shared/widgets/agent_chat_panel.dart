import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:markdown/markdown.dart' as md;

import '../../core/models/chat_message.dart';
import '../../core/providers/app_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';

class AgentChatPanel extends ConsumerStatefulWidget {
  const AgentChatPanel({super.key});

  @override
  ConsumerState<AgentChatPanel> createState() => _AgentChatPanelState();
}

class _AgentChatPanelState extends ConsumerState<AgentChatPanel> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    ref.read(agentChatProvider.notifier).sendMessage(text);
    // Scroll after the new message is painted
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(agentChatProvider);

    // Auto-scroll whenever new content arrives (but not when older pages are
    // prepended, otherwise the viewport would jump to the bottom).
    ref.listen(agentChatProvider, (prev, next) {
      final lastText = next.messages.isEmpty ? '' : next.messages.last.text;
      final prevLastText = (prev == null || prev.messages.isEmpty)
          ? ''
          : prev.messages.last.text;
      final grew = prev == null ||
          prev.messages.length != next.messages.length ||
          prevLastText != lastText;
      final finishedTyping = (prev?.isTyping ?? false) && !next.isTyping;
      if (prev?.isLoadingOlder != true && (grew || finishedTyping)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    });

    return Container(
      width: 340,
      decoration: const BoxDecoration(
        color: AppColors.ui01,
        border: Border(left: BorderSide(color: AppColors.divider, width: 1)),
      ),
      child: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          _PanelHeader(
            onClose: () =>
                ref.read(agentChatOpenProvider.notifier).state = false,
            onClear: () => ref.read(agentChatProvider.notifier).clear(),
          ),

          const Divider(height: 1, color: AppColors.divider),

          if (chatState.isLoadingChat)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
              backgroundColor: AppColors.ui03,
            ),

          if (chatState.error != null)
            _ChatErrorBanner(
              message: chatState.error ?? '',
              onRetry: () {
                final uid = chatState.activeChatUid;
                if (uid != null) {
                  ref.read(agentChatProvider.notifier).loadChat(uid);
                } else {
                  ref.read(agentChatProvider.notifier).clearError();
                }
              },
              onDismiss: () => ref.read(agentChatProvider.notifier).clearError(),
            ),

          // ── Messages ──────────────────────────────────────────────────────
          Expanded(
            child: Builder(
              builder: (context) {
                final showOlder =
                    chatState.hasMoreMessages &&
                    chatState.activeChatUid != null;
                final headerCount = showOlder ? 1 : 0;
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount:
                      chatState.messages.length +
                      (chatState.isTyping ? 1 : 0) +
                      headerCount,
                  itemBuilder: (context, i) {
                    if (showOlder && i == 0) {
                      return _LoadOlderTile(
                        isLoading: chatState.isLoadingOlder,
                        onTap: () => ref
                            .read(agentChatProvider.notifier)
                            .loadOlderMessages(),
                      );
                    }
                    final index = i - headerCount;
                    if (chatState.isTyping &&
                        index == chatState.messages.length) {
                      return const _TypingIndicator();
                    }
                    return _MessageBubble(message: chatState.messages[index]);
                  },
                );
              },
            ),
          ),

          const Divider(height: 1, color: AppColors.divider),

          // ── Input ─────────────────────────────────────────────────────────
          _InputBar(
            controller: _inputController,
            focusNode: _focusNode,
            isTyping: chatState.isTyping,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────
class _PanelHeader extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onClear;

  const _PanelHeader({required this.onClose, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Pulse dot
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.supportSuccess,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Phrase Assistant',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            // History button
            _HeaderBtn(
              icon: Icons.history,
              tooltip: 'Chat history',
              onTap: () => context.push(AppRoutes.chatHistory),
            ),
            const SizedBox(width: 4),
            // Clear button
            _HeaderBtn(
              icon: Icons.delete_sweep_outlined,
              tooltip: 'Clear conversation',
              onTap: onClear,
            ),
            const SizedBox(width: 4),
            // Close button
            _HeaderBtn(
              icon: Icons.close,
              tooltip: 'Close panel',
              onTap: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Message bubble
// ─────────────────────────────────────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: isUser
                ? _UserBubble(text: message.text)
                : _AgentBubble(message: message),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// Plain text — users type prose, not markdown
class _UserBubble extends StatelessWidget {
  final String text;
  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(2),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 13,
          height: 1.5,
          color: Colors.white,
        ),
      ),
    );
  }
}

// Markdown-rendered bubble for agent messages
class _AgentBubble extends StatelessWidget {
  final ChatMessage message;
  const _AgentBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: message.isError
            ? AppColors.supportError.withValues(alpha: 0.1)
            : AppColors.ui02,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
          bottomLeft: Radius.circular(2),
          bottomRight: Radius.circular(12),
        ),
        border: message.isError
            ? Border.all(
                color: AppColors.supportError.withValues(alpha: 0.3),
                width: 1,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.isError)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 16,
                    color: AppColors.supportError,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Error',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.supportError,
                    ),
                  ),
                ],
              ),
            ),
          MarkdownBody(
            data: message.text,
            shrinkWrap: true,
            extensionSet: md.ExtensionSet(
              md.ExtensionSet.gitHubFlavored.blockSyntaxes,
              <md.InlineSyntax>[
                md.EmojiSyntax(),
                ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
              ],
            ),
            styleSheet: MarkdownStyleSheet(
              // Paragraph
              p: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                height: 1.6,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textPrimary,
              ),
              pPadding: EdgeInsets.zero,
              // Bold
              strong: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textPrimary,
              ),
              // Italic
              em: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textSecondary,
              ),
              // Inline code  `word`
              code: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 12,
                color: AppColors.tagCool,
                backgroundColor: Color(0xFF1A2740),
              ),
              // Fenced code block
              codeblockDecoration: BoxDecoration(
                color: AppColors.uiBackground,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.divider),
              ),
              codeblockPadding: const EdgeInsets.all(10),
              // Block quote
              blockquote: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textSecondary,
              ),
              blockquoteDecoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.primary, width: 3),
                ),
              ),
              blockquotePadding: const EdgeInsets.only(left: 12),
              // Headings
              h1: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textPrimary,
              ),
              h2: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textPrimary,
              ),
              h3: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: message.isError
                    ? AppColors.supportError
                    : AppColors.textPrimary,
              ),
              // Lists
              listBullet: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                color: AppColors.primary,
              ),
              listIndent: 16,
              // Horizontal rule
              horizontalRuleDecoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.divider, width: 1),
                ),
              ),
              blockSpacing: 8,
            ),
          ),
          if (message.isError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Consumer(
                builder: (context, ref, _) {
                  return SizedBox(
                    height: 28,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(agentChatProvider.notifier).retryLastMessage();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.supportError,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text(
                        'Retry',
                        style: TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Load / error banner
// ─────────────────────────────────────────────────────────────────────────────
class _ChatErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  const _ChatErrorBanner({
    required this.message,
    required this.onRetry,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppColors.supportError.withValues(alpha: 0.12),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            size: 16,
            color: AppColors.supportError,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 12,
                color: AppColors.supportError,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
          IconButton(
            icon: const Icon(Icons.close, size: 14),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Load older messages
// ─────────────────────────────────────────────────────────────────────────────
class _LoadOlderTile extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _LoadOlderTile({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: isLoading
            ? const Padding(
                padding: EdgeInsets.all(8),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              )
            : TextButton(
                onPressed: onTap,
                child: const Text(
                  'Load earlier messages',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Typing indicator ("..." dots)
// ─────────────────────────────────────────────────────────────────────────────
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Agent avatar
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.ui02,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
                bottomLeft: Radius.circular(2),
              ),
            ),
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    // Stagger each dot by 200ms
                    final progress = (_ctrl.value - i * 0.22).clamp(0.0, 1.0);
                    final opacity =
                        (0.3 +
                        0.7 *
                            (0.5 - (progress - 0.5).abs() * 2).clamp(0.0, 1.0));
                    return Padding(
                      padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
                      child: Opacity(
                        opacity: opacity,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.ui05,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Input bar
// ─────────────────────────────────────────────────────────────────────────────
class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isTyping;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.isTyping,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.ui01,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Ask about a word or phrase…',
                  hintStyle: const TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: AppColors.ui02,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1,
                    ),
                  ),
                  isDense: true,
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Send button
          AnimatedOpacity(
            opacity: isTyping ? 0.4 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: isTyping ? null : onSend,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.send_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
