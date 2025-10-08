import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../domain/entities/message.dart';
import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/users_provider.dart';
import '../../../domain/entities/user.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/app_error_widget.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/sync_status_widget.dart';
import '../../widgets/common/user_avatar.dart';

class ConversationsPage extends ConsumerStatefulWidget {
  const ConversationsPage({super.key});

  @override
  ConsumerState<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends ConsumerState<ConversationsPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = ref.read(conversationListProvider);
      if (state.hasMore && !state.isLoadingMore) {
        ref.read(conversationListProvider.notifier).load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final currentUser = authState.user;
    final conversationState = ref.watch(conversationListProvider);
    final conversationNotifier = ref.read(conversationListProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          const SyncIndicator(),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          if (_searchController.text.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search conversations...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() {}),
              ),
            ),

          // Conversations List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Unread'),
                    selected: conversationState.showUnreadOnly,
                    onSelected: (_) => conversationNotifier.toggleUnreadFilter(),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('All'),
                    selected: conversationState.filter == ConversationFilter.all,
                    onSelected: (_) => conversationNotifier.setFilter(ConversationFilter.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Direct'),
                    selected: conversationState.filter == ConversationFilter.direct,
                    onSelected: (_) => conversationNotifier.setFilter(ConversationFilter.direct),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Group'),
                    selected: conversationState.filter == ConversationFilter.group,
                    onSelected: (_) => conversationNotifier.setFilter(ConversationFilter.group),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildConversationsList(
              state: conversationState,
              notifier: conversationNotifier,
              currentUser: currentUser,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewConversationDialog,
        child: const Icon(Icons.chat),
      ),
    );
  }

  Widget _buildConversationsList({
    required ConversationListState state,
    required ConversationListNotifier notifier,
    required User? currentUser,
  }) {
    if (state.isInitialLoading) {
      return const AppLoading();
    }

    if (state.error != null && state.conversations.isEmpty) {
      return AppErrorWidget(message: state.error!, onRetry: notifier.load);
    }

    if (state.showEmpty) {
      return const EmptyConversations();
    }

    final query = (state.searchQuery ?? '').toLowerCase();
    var conversations = state.conversations;
    if (state.showUnreadOnly) {
      conversations = conversations.where((conversation) => conversation.hasUnreadMessages).toList();
    }

    switch (state.filter) {
      case ConversationFilter.direct:
        conversations = conversations.where((conversation) => !conversation.isGroup).toList();
        break;
      case ConversationFilter.group:
        conversations = conversations.where((conversation) => conversation.isGroup).toList();
        break;
      case ConversationFilter.all:
        break;
    }
    if (query.isNotEmpty) {
      conversations = conversations.where((conversation) {
        final titleMatch = conversation.displayTitle.toLowerCase().contains(
          query,
        );
        final lastMessageMatch =
            (conversation.lastMessage?.content.toLowerCase().contains(query) ??
            false);
        return titleMatch || lastMessageMatch;
      }).toList();
    }

    final shouldShowLoader = state.hasMore && state.isLoadingMore;
    final itemCount = shouldShowLoader
        ? conversations.length + 1
        : conversations.length;

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index >= conversations.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final conversation = conversations[index];
          return _buildConversationTile(conversation, currentUser);
        },
      ),
    );
  }

  Widget _buildConversationTile(Conversation conversation, User? currentUser) {
    final otherParticipant =
        conversation.getOtherParticipant(currentUser?.id ?? 0);
    final theme = Theme.of(context);
    final presenceText = _formatPresence(
      conversation.lastActivityAt ?? conversation.updatedAt,
    );
    final presenceBadgeColor = _presenceBadgeColor(
      conversation.lastActivityAt ?? conversation.updatedAt,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Stack(
          children: [
            UserAvatar(user: otherParticipant, size: AvatarSize.medium),
            if (conversation.hasUnreadMessages)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: presenceBadgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                conversation.displayTitle,
                style: TextStyle(
                  fontWeight: conversation.hasUnreadMessages
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            if (conversation.isPinned)
              Icon(Icons.push_pin, size: 16, color: theme.colorScheme.primary),
            if (conversation.isMuted)
              Icon(Icons.volume_off, size: 16, color: Colors.grey[600]),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (conversation.lastMessage != null) ...[
              Text(
                _getLastMessagePreview(conversation.lastMessage!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: conversation.hasUnreadMessages
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              presenceText,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  _formatTime(
                    conversation.lastActivityAt ?? conversation.updatedAt,
                  ),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                if (conversation.hasUnreadMessages) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${conversation.unreadCount}',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => AppNavigation.toChat(
          context,
          conversation.id.toString(),
          conversationName: conversation.displayTitle,
        ),
      ),
    );
  }

  String _formatPresence(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) {
      return 'Active now';
    }
    if (diff.inHours < 1) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inDays < 1) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }

  Color _presenceBadgeColor(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 5) {
      return Colors.green;
    }
    if (diff.inHours < 1) {
      return Colors.orange;
    }
    return Colors.grey;
  }

  String _getLastMessagePreview(Message message) {
    switch (message.type) {
      case MessageType.text:
        return message.content;
      case MessageType.image:
        return '📷 Photo';
      case MessageType.file:
        return '📎 File';
      case MessageType.audio:
        return '🎵 Audio';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.location:
        return '📍 Location';
      case MessageType.system:
        return message.content;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _showSearchDialog() {
    final notifier = ref.read(conversationListProvider.notifier);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Conversations'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter search term...',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            notifier.updateSearch(value);
            setState(() {});
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showNewConversationDialog() async {
    final currentUser = ref.read(authProvider).user;
    final result = await showModalBottomSheet<_NewConversationResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: _ParticipantSelectionSheet(
          currentUserId: currentUser?.id,
        ),
      ),
    );

    if (!mounted || result == null || result.participantIds.isEmpty) {
      return;
    }

    final notifier = ref.read(conversationListProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final conversation = await notifier.createConversation(
      result.participantIds,
      title: result.title?.trim().isEmpty == true ? null : result.title?.trim(),
    );

    if (!mounted) return;

    if (conversation == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to start conversation')),
      );
      return;
    }

    messenger.showSnackBar(
      const SnackBar(content: Text('Conversation started')),
    );
    AppNavigation.toChat(
      context,
      conversation.id.toString(),
      conversationName: conversation.displayTitle,
    );
  }
}

class _NewConversationResult {
  const _NewConversationResult({
    required this.participantIds,
    this.title,
  });

  final List<int> participantIds;
  final String? title;
}

class _ParticipantSelectionSheet extends ConsumerStatefulWidget {
  const _ParticipantSelectionSheet({
    super.key,
    this.currentUserId,
  });

  final int? currentUserId;

  @override
  ConsumerState<_ParticipantSelectionSheet> createState() =>
      _ParticipantSelectionSheetState();
}

class _ParticipantSelectionSheetState
    extends ConsumerState<_ParticipantSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final Set<int> _selectedIds = {};
  final Map<int, User> _selectedUsers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(usersProvider);
      ref.read(usersProvider.notifier).loadUsers(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    ref.invalidate(usersProvider);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersState = ref.watch(usersProvider);
    final users = usersState.users
        .where((user) => user.id != widget.currentUserId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select participants'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: MediaQuery.of(context).viewInsets + const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name or email...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(usersProvider.notifier).searchUsers('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    ref.read(usersProvider.notifier).searchUsers(value);
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                if (_selectedIds.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selectedIds.map((id) {
                        final user = _selectedUsers[id];
                        return InputChip(
                          label: Text(user?.name ?? 'User $id'),
                          onDeleted: () {
                            if (user != null) {
                              _toggleSelection(user);
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ),
                if (_selectedIds.length > 1) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Conversation name (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: usersState.isLoading && users.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      final isSelected = _selectedIds.contains(user.id);
                      return CheckboxListTile(
                        value: isSelected,
                        onChanged: (_) => _toggleSelection(user),
                        title: Text(user.name),
                        subtitle: Text(user.email),
                        secondary: UserAvatar(
                          user: user,
                          size: AvatarSize.small,
                        ),
                      );
                    },
                  ),
          ),
          if (usersState.isLoadingMore)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedIds.isEmpty
                    ? null
                    : () {
                        Navigator.pop(
                          context,
                          _NewConversationResult(
                            participantIds: _selectedIds.toList(),
                            title: _titleController.text,
                          ),
                        );
                      },
                child: const Text('Start conversation'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleSelection(User user) {
    setState(() {
      if (_selectedIds.contains(user.id)) {
        _selectedIds.remove(user.id);
        _selectedUsers.remove(user.id);
      } else {
        _selectedIds.add(user.id);
        _selectedUsers[user.id] = user;
      }
    });
  }
}
