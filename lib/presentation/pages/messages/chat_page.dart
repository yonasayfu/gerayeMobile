import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/message.dart';
import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../widgets/common/app_error_widget.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/sync_status_widget.dart';
import '../../widgets/common/user_avatar.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String conversationId;
  final String? conversationName;

  const ChatPage({
    super.key,
    required this.conversationId,
    this.conversationName,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _isTyping = false;
  late final int _conversationId;

  @override
  void initState() {
    super.initState();
    _conversationId = int.tryParse(widget.conversationId) ?? 0;
    _scrollController.addListener(_onScroll);
    _messageController.addListener(_onMessageChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _conversationId <= 0) {
        return;
      }
      ref
          .read(messageThreadProvider(_conversationId).notifier)
          .markConversationRead();
    });

    if (_conversationId > 0) {
      ref.listen<MessageThreadState>(messageThreadProvider(_conversationId), (
        previous,
        next,
      ) {
        if (!mounted || next.error == null || next.error == previous?.error) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (_conversationId <= 0) return;
      final state = ref.read(messageThreadProvider(_conversationId));
      if (state.hasMore && !state.isLoadingMore) {
        ref.read(messageThreadProvider(_conversationId).notifier).load();
      }
    }
  }

  void _onMessageChanged() {
    final isTyping = _messageController.text.isNotEmpty;
    if (isTyping != _isTyping) {
      setState(() {
        _isTyping = isTyping;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final currentUser = authState.user;

    if (_conversationId <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Messages')),
        body: const Center(child: Text('Conversation not found.')),
      );
    }

    final threadState = ref.watch(messageThreadProvider(_conversationId));
    final threadNotifier = ref.read(
      messageThreadProvider(_conversationId).notifier,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar.small(
              name:
                  widget.conversationName ??
                  'Conversation ${widget.conversationId}',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.conversationName ??
                        'Conversation ${widget.conversationId}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text(
                    'Online', // Replace with actual status
                    style: TextStyle(fontSize: 12, color: Colors.green[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [SyncIndicator()],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: _buildMessagesList(
              currentUser: currentUser,
              state: threadState,
              notifier: threadNotifier,
            ),
          ),

          // Message Input
          _buildMessageInput(threadState, threadNotifier),
        ],
      ),
    );
  }

  Widget _buildMessagesList({
    required user,
    required MessageThreadState state,
    required MessageThreadNotifier notifier,
  }) {
    if (state.isInitialLoading) {
      return const AppLoading();
    }

    if (state.error != null && state.messages.isEmpty) {
      return AppErrorWidget(message: state.error!, onRetry: notifier.load);
    }

    if (state.showEmpty) {
      return const Center(
        child: Text('No messages yet. Start the conversation!'),
      );
    }

    final messages = state.messages;
    final itemCount = messages.length + (state.isLoadingMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.all(16),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (state.isLoadingMore && index == itemCount - 1) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final message = messages[index];
          final isMe = user?.id != null && message.senderId == user!.id;
          return _buildMessageBubble(message, isMe);
        },
      ),
    );
  }

  Widget _buildMessageBubble(Message message, bool isMe) {
    final theme = Theme.of(context);
    final isPending = message.status == MessageStatus.sending;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isMe
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomLeft: isMe
                      ? const Radius.circular(20)
                      : const Radius.circular(4),
                  bottomRight: isMe
                      ? const Radius.circular(4)
                      : const Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: TextStyle(
                      color: isMe
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatMessageTime(message.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: isMe
                          ? theme.colorScheme.onPrimary.withOpacity(0.7)
                          : theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
                    ),
                  ),
                  if (isPending) const SizedBox(height: 4),
                  if (isPending)
                    Text(
                      'Sending…',
                      style: TextStyle(
                        fontSize: 11,
                        color: isMe
                            ? theme.colorScheme.onPrimary.withOpacity(0.6)
                            : theme.colorScheme.onSurfaceVariant.withOpacity(
                                0.6,
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(
    MessageThreadState state,
    MessageThreadNotifier notifier,
  ) {
    final theme = Theme.of(context);
    final canSend = _isTyping && !state.isSending;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file),
            onPressed: _showAttachmentOptions,
            tooltip: 'Add attachment',
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceVariant,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) {
                if (canSend) {
                  _sendMessage(notifier);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            onPressed: state.isSending || !canSend
                ? null
                : () => _sendMessage(notifier),
            child: state.isSending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
          ),
        ],
      ),
    );
  }

  String _formatMessageTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _sendMessage(MessageThreadNotifier notifier) {
    final text = _messageController.text.trim();
    if (text.isEmpty || _conversationId <= 0) return;
    notifier.sendMessage(text);
    _messageController.clear();
    _focusNode.requestFocus();
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
