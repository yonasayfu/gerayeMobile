import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../domain/entities/message.dart';
import '../../../domain/entities/user.dart';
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
  Timer? _typingDebounce;
  bool _typingNotified = false;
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
        if (!mounted) {
          return;
        }

        if (next.error != null && next.error != previous?.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.error!)),
          );
        }

        if (next.editingMessage != previous?.editingMessage) {
          if (next.editingMessage != null) {
            _messageController.text = next.editingMessage!.content;
            _messageController.selection = TextSelection.fromPosition(
              TextPosition(offset: _messageController.text.length),
            );
            _focusNode.requestFocus();
            setState(() {
              _isTyping = _messageController.text.isNotEmpty;
            });
          } else if (!_isTyping) {
            _messageController.clear();
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _typingDebounce?.cancel();
    if (_conversationId > 0) {
      ref.read(messageThreadProvider(_conversationId).notifier).sendTypingStatus(false);
    }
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

    if (_conversationId <= 0) {
      return;
    }

    final notifier = ref.read(messageThreadProvider(_conversationId).notifier);

    if (isTyping) {
      if (!_typingNotified) {
        notifier.sendTypingStatus(true);
        _typingNotified = true;
      }
      _typingDebounce?.cancel();
      _typingDebounce = Timer(const Duration(seconds: 3), () async {
        await notifier.sendTypingStatus(false);
        _typingNotified = false;
      });
    } else {
      _typingDebounce?.cancel();
      if (_typingNotified) {
        notifier.sendTypingStatus(false);
        _typingNotified = false;
      }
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
    final theme = Theme.of(context);
    final conversationListState = ref.watch(conversationListProvider);
    final conversation = _findConversation(
      conversationListState.conversations,
      _conversationId,
    );
    final otherParticipant = _resolveOtherParticipant(
      conversation,
      currentUser,
    );
    final headerName = conversation?.displayTitle ??
        widget.conversationName ??
        'Conversation ${widget.conversationId}';
    final statusText = _buildPresenceStatus(
      threadState,
      conversation,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar.small(
              user: otherParticipant,
              name: headerName,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12,
                      color: threadState.isOtherTyping
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showConversationDetails(
              threadState,
              conversation,
              otherParticipant,
            ),
          ),
          const SyncIndicator(),
        ],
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
    required User? currentUser,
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
          final isMe =
              currentUser?.id != null && message.senderId == currentUser!.id;
          return _buildMessageBubble(message, isMe);
        },
      ),
    );
  }

  Widget _buildMessageBubble(Message message, bool isMe) {
    final theme = Theme.of(context);
    final isPending = message.status == MessageStatus.sending;
    final showContent = message.content.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: GestureDetector(
              onLongPress: () => _showMessageActions(message, isMe),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    if (message.replyTo != null)
                      _buildReplyPreview(message.replyTo!, isMe, theme),
                    if (message.hasAttachments) ...[
                      ..._buildAttachmentTiles(
                        message.attachments,
                        isMe,
                        theme,
                      ),
                      if (showContent) const SizedBox(height: 8),
                    ],
                    if (showContent)
                      Text(
                        message.content,
                        style: TextStyle(
                          color: isMe
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatMessageTime(message.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: isMe
                                ? theme.colorScheme.onPrimary.withOpacity(0.7)
                                : theme.colorScheme.onSurfaceVariant
                                    .withOpacity(0.7),
                          ),
                        ),
                        if (message.isEdited) ...[
                          const SizedBox(width: 6),
                          Text(
                            'Edited',
                            style: TextStyle(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                              color: isMe
                                  ? theme.colorScheme.onPrimary.withOpacity(0.6)
                                  : theme.colorScheme.onSurfaceVariant
                                      .withOpacity(0.6),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (isPending) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Sending…',
                        style: TextStyle(
                          fontSize: 11,
                          color: isMe
                              ? theme.colorScheme.onPrimary.withOpacity(0.6)
                              : theme.colorScheme.onSurfaceVariant
                                  .withOpacity(0.6),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAttachmentTiles(
    List<MessageAttachment> attachments,
    bool isMine,
    ThemeData theme,
  ) {
    return attachments
        .map(
          (attachment) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _AttachmentTile(
              attachment: attachment,
              isMine: isMine,
              onTap: () => _openAttachment(attachment),
            ),
          ),
        )
        .toList();
  }

  Future<void> _openAttachment(MessageAttachment attachment) async {
    final url = attachment.fileUrl ?? attachment.filePath;
    if (url.isEmpty) {
      _showSnackBar('Attachment unavailable');
      return;
    }

    Uri? uri = Uri.tryParse(url);
    if (uri != null && !uri.hasScheme) {
      final baseUri = Uri.parse(ApiEndpoints.baseUrl);
      uri = baseUri.resolve(url);
    }
    if (uri == null) {
      _showSnackBar('Attachment link is invalid');
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      _showSnackBar('No app available to open this file');
    }
  }

  Widget _buildMessageInput(
    MessageThreadState state,
    MessageThreadNotifier notifier,
  ) {
    final theme = Theme.of(context);
    final canSend = (_isTyping || state.editingMessage != null) && !state.isSending;
    final isEditing = state.editingMessage != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.replyingTo != null || state.editingMessage != null)
          _buildComposerContextBar(state, theme, notifier),
        Container(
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
                    : Icon(isEditing ? Icons.check : Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReplyPreview(Message message, bool isMine, ThemeData theme) {
    final title = message.sender?.name ?? 'Unknown user';
    final preview = message.content.isNotEmpty
        ? message.content
        : message.hasAttachments
            ? 'Attachment'
            : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMine
            ? theme.colorScheme.primaryContainer.withOpacity(0.35)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (preview.isNotEmpty)
            Text(
              preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  String _formatMessageTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _sendMessage(MessageThreadNotifier notifier) async {
    final threadState = ref.read(messageThreadProvider(_conversationId));
    final text = _messageController.text.trim();
    final isEditing = threadState.editingMessage != null;

    if (text.isEmpty && !isEditing) {
      return;
    }
    if (_conversationId <= 0) {
      return;
    }

    await notifier.sendMessage(
      text,
      replyToId: threadState.replyingTo?.id,
    );

    final latest = ref.read(messageThreadProvider(_conversationId));
    if (latest.editingMessage == null) {
      _messageController.clear();
      setState(() {
        _isTyping = false;
      });
    }
    _typingDebounce?.cancel();
    if (_typingNotified) {
      await notifier.sendTypingStatus(false);
      _typingNotified = false;
    }
    _focusNode.requestFocus();
  }

  void _showConversationDetails(
    MessageThreadState state,
    Conversation? conversation,
    User? fallbackUser,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final participants = conversation?.participants ??
            (fallbackUser != null ? [fallbackUser] : <User>[]);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          builder: (context, controller) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation?.displayTitle ?? fallbackUser?.name ?? 'Conversation',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy),
                      tooltip: 'Copy conversation ID',
                      onPressed: conversation == null
                          ? null
                          : () {
                              Clipboard.setData(
                                ClipboardData(text: conversation.id.toString()),
                              );
                              _showSnackBar('Conversation ID copied');
                            },
                    ),
                  ],
                ),
                if (conversation != null) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.group_outlined, size: 16),
                        label: Text(conversation.isGroup ? 'Group chat' : 'Direct chat'),
                      ),
                      if (conversation.isMuted)
                        const Chip(
                          avatar: Icon(Icons.volume_off, size: 16),
                          label: Text('Muted'),
                        ),
                      if (conversation.isPinned)
                        const Chip(
                          avatar: Icon(Icons.push_pin, size: 16),
                          label: Text('Pinned'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Started ${_formatTimestamp(conversation.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Last active ${_formatTimestamp(conversation.updatedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Participants',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (participants.isEmpty)
                  const Text('No other participants found'),
                if (participants.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: participants.length,
                      itemBuilder: (context, index) {
                        final participant = participants[index];
                        final email = participant.email;
                        return ListTile(
                          leading: UserAvatar(
                            user: participant,
                            size: AvatarSize.small,
                          ),
                          title: Text(participant.name),
                          subtitle: Text(
                            email ?? 'No email available',
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.email_outlined),
                                tooltip: 'Email',
                                onPressed: email == null
                                    ? null
                                    : () => _launchEmail(email),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy),
                                tooltip: 'Copy email',
                                onPressed: email == null
                                    ? null
                                    : () {
                                        Clipboard.setData(ClipboardData(text: email));
                                        _showSnackBar('Email copied');
                                      },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Photo or Video'),
              onTap: () {
                Navigator.pop(context);
                _pickAttachments(FileType.media);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('Document'),
              onTap: () {
                Navigator.pop(context);
                _pickAttachments(
                  FileType.custom,
                  allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx', 'txt'],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAttachments(
    FileType type, {
    List<String>? allowedExtensions,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: type,
      allowedExtensions: allowedExtensions,
      allowMultiple: true,
    );

    if (!mounted || result == null) {
      return;
    }

    final paths = result.files
        .where((file) => file.path != null && file.path!.isNotEmpty)
        .map((file) => file.path!)
        .toList();

    if (paths.isEmpty) {
      _showSnackBar('Unable to read the selected file');
      return;
    }

    await ref
        .read(messageThreadProvider(_conversationId).notifier)
        .sendFiles(paths);
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) {
      return 'just now';
    }
    if (diff.inHours < 1) {
      return '${diff.inMinutes} minutes ago';
    }
    if (diff.inDays < 1) {
      return '${diff.inHours} hours ago';
    }
    return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    final launched = await launchUrl(uri);
    if (!launched) {
      _showSnackBar('No email app available');
    }
  }
  
  Widget _buildComposerContextBar(
    MessageThreadState state,
    ThemeData theme,
    MessageThreadNotifier notifier,
  ) {
    final replyingTo = state.replyingTo;
    final editingMessage = state.editingMessage;
    final isEditing = editingMessage != null;
    final title = isEditing
        ? 'Editing message'
        : replyingTo != null
            ? 'Replying to ${replyingTo.sender?.name ?? 'user'}'
            : '';
    final preview = isEditing
        ? editingMessage!.content
        : replyingTo?.content ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        border: Border(
          top: BorderSide(color: theme.dividerColor),
          bottom: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isEditing ? Icons.edit_outlined : Icons.reply,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (preview.isNotEmpty)
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              notifier.cancelComposerAction();
              _messageController.clear();
              _typingDebounce?.cancel();
              if (_typingNotified) {
                await notifier.sendTypingStatus(false);
                _typingNotified = false;
              }
              setState(() {
                _isTyping = false;
              });
            },
          ),
        ],
      ),
    );
  }


  Conversation? _findConversation(List<Conversation> conversations, int id) {
    for (final conversation in conversations) {
      if (conversation.id == id) {
        return conversation;
      }
    }
    return null;
  }

  User? _resolveOtherParticipant(Conversation? conversation, User? currentUser) {
    if (conversation == null) {
      return null;
    }
    if (currentUser == null) {
      return conversation.participants.isNotEmpty
          ? conversation.participants.first
          : null;
    }
    if (conversation.isGroup) {
      return null;
    }
    return conversation.getOtherParticipant(currentUser.id);
  }

  String _buildPresenceStatus(
    MessageThreadState state,
    Conversation? conversation,
  ) {
    if (state.isOtherTyping) {
      return 'Typing…';
    }
    final lastActivity = conversation?.lastActivityAt ?? conversation?.updatedAt;
    if (lastActivity == null) {
      return 'Recently active';
    }
    final diff = DateTime.now().difference(lastActivity);
    if (diff.inMinutes < 1) {
      return 'Active now';
    }
    if (diff.inHours < 1) {
      return 'Active ${diff.inMinutes}m ago';
    }
    if (diff.inDays < 1) {
      return 'Active ${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return 'Active ${diff.inDays}d ago';
    }
    return 'Last seen ${lastActivity.month}/${lastActivity.day}/${lastActivity.year}';
  }


  void _showMessageActions(Message message, bool isMine) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(context);
                _startReply(message);
              },
            ),
            if (isMine) ...[
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  _startEdit(message);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete'),
                onTap: () async {
                  Navigator.pop(context);
                  await _confirmDelete(message);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _startReply(Message message) {
    ref.read(messageThreadProvider(_conversationId).notifier).startReply(message);
    _focusNode.requestFocus();
  }

  void _startEdit(Message message) {
    ref.read(messageThreadProvider(_conversationId).notifier).startEdit(message);
  }

  Future<void> _confirmDelete(Message message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text('This action will permanently remove the message.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await ref
        .read(messageThreadProvider(_conversationId).notifier)
        .deleteMessage(message);
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({
    required this.attachment,
    required this.isMine,
    required this.onTap,
  });

  final MessageAttachment attachment;
  final bool isMine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = attachment.fileUrl ?? attachment.filePath;

    if (attachment.isImage) {
      return GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: url.isNotEmpty
                ? Image.network(url, fit: BoxFit.cover)
                : Container(
                    color: theme.colorScheme.surfaceVariant,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image, size: 32),
                  ),
          ),
        ),
      );
    }

    final icon = attachment.isAudio
        ? Icons.audiotrack
        : attachment.isVideo
            ? Icons.videocam
            : Icons.insert_drive_file;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isMine
              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.fileName,
                    style: theme.textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    attachment.formattedFileSize,
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.download, size: 18, color: theme.colorScheme.onSurface),
          ],
        ),
      ),
    );
  }
}
