import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';

final _messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return getIt<MessageRepository>();
});

enum ConversationFilter { all, direct, group }

class ConversationListState {
  final List<Conversation> conversations;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasMore;
  final int nextPage;
  final String? error;
  final String? searchQuery;
  final bool showUnreadOnly;
  final ConversationFilter filter;

  const ConversationListState({
    this.conversations = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.nextPage = 1,
    this.error,
    this.searchQuery,
    this.showUnreadOnly = false,
    this.filter = ConversationFilter.all,
  });

  bool get isInitialLoading => isLoading && conversations.isEmpty;
  bool get showEmpty => !isLoading && conversations.isEmpty && error == null;

  ConversationListState copyWith({
    List<Conversation>? conversations,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMore,
    int? nextPage,
    String? error,
    bool clearError = false,
    String? searchQuery,
    bool? showUnreadOnly,
    ConversationFilter? filter,
  }) {
    return ConversationListState(
      conversations: conversations ?? this.conversations,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      showUnreadOnly: showUnreadOnly ?? this.showUnreadOnly,
      filter: filter ?? this.filter,
    );
  }
}

class ConversationListNotifier extends StateNotifier<ConversationListState> {
  ConversationListNotifier(this._repository)
    : super(const ConversationListState());

  static const int _pageSize = AppConstants.defaultPageSize;
  final MessageRepository _repository;
  bool _isFetching = false;

  Future<void> load({bool refresh = false}) async {
    if (_isFetching && !refresh) {
      return;
    }

    final existing = state.conversations;
    final nextPage = refresh ? 1 : state.nextPage;

    if (refresh) {
      state = state.copyWith(
        isLoading: existing.isEmpty,
        isRefreshing: existing.isNotEmpty,
        isLoadingMore: false,
        hasMore: true,
        nextPage: 1,
        clearError: true,
      );
    } else if (existing.isEmpty) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(isLoadingMore: true, clearError: true);
    }

    _isFetching = true;

    final result = await _repository.getConversations(
      page: nextPage,
      limit: _pageSize,
    );

    result.fold(
      (failure) {
        _handleFailure(failure, refresh: refresh);
      },
      (conversations) {
        final merged = _mergeConversations(
          refresh ? <Conversation>[] : existing,
          conversations,
        );

        final hasMore = conversations.length >= _pageSize;
        state = state.copyWith(
          conversations: merged,
          isLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          hasMore: hasMore,
          nextPage: hasMore ? nextPage + 1 : nextPage,
          clearError: true,
        );
      },
    );

    _isFetching = false;
  }

  Future<Conversation?> createConversation(
    List<int> participantIds, {
    String? title,
  }) async {
    final result = await _repository.createConversation(
      participantIds,
      title: title,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return null;
      },
      (conversation) {
        final updated = _mergeConversations(
          state.conversations,
          [conversation],
        );
        state = state.copyWith(
          conversations: updated,
          clearError: true,
        );
        return conversation;
      },
    );
  }

  Future<void> refresh() => load(refresh: true);

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void updateSearch(String? query) {
    final normalized = query?.trim();
    state = state.copyWith(
      searchQuery: normalized?.isEmpty == true ? null : normalized,
    );
  }

  void toggleUnreadFilter() {
    state = state.copyWith(showUnreadOnly: !state.showUnreadOnly);
  }

  void setFilter(ConversationFilter filter) {
    if (state.filter == filter) {
      return;
    }
    state = state.copyWith(filter: filter);
  }

  void _handleFailure(Failure failure, {required bool refresh}) {
    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      error: failure.message ?? 'Failed to load conversations',
    );
  }

  List<Conversation> _mergeConversations(
    List<Conversation> existing,
    List<Conversation> incoming,
  ) {
    final map = <int, Conversation>{
      for (final convo in existing) convo.id: convo,
    };
    for (final conversation in incoming) {
      map[conversation.id] = conversation;
    }

    final items = map.values.toList();
    items.sort((a, b) {
      final aDate = a.lastActivityAt ?? a.updatedAt;
      final bDate = b.lastActivityAt ?? b.updatedAt;
      return bDate.compareTo(aDate);
    });
    return items;
  }
}

final conversationListProvider =
    StateNotifierProvider.autoDispose<
      ConversationListNotifier,
      ConversationListState
    >((ref) {
      final repository = ref.watch(_messageRepositoryProvider);
      final notifier = ConversationListNotifier(repository);
      notifier.load();
      return notifier;
    });

class MessageThreadState {
  final List<Message> messages;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool isSending;
  final bool isDeleting;
  final bool hasMore;
  final int nextPage;
  final String? error;
  final Message? replyingTo;
  final Message? editingMessage;
  final bool isOtherTyping;

  const MessageThreadState({
    this.messages = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.isSending = false,
    this.isDeleting = false,
    this.hasMore = true,
    this.nextPage = 1,
    this.error,
    this.replyingTo,
    this.editingMessage,
    this.isOtherTyping = false,
  });

  bool get isInitialLoading => isLoading && messages.isEmpty;
  bool get showEmpty => !isLoading && messages.isEmpty && error == null;

  MessageThreadState copyWith({
    List<Message>? messages,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? isSending,
    bool? isDeleting,
    bool? hasMore,
    int? nextPage,
    String? error,
    bool clearError = false,
    Message? replyingTo,
    bool removeReply = false,
    Message? editingMessage,
    bool removeEditing = false,
    bool? isOtherTyping,
  }) {
    return MessageThreadState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSending: isSending ?? this.isSending,
      isDeleting: isDeleting ?? this.isDeleting,
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      error: clearError ? null : (error ?? this.error),
      replyingTo: removeReply
          ? null
          : replyingTo ?? this.replyingTo,
      editingMessage: removeEditing
          ? null
          : editingMessage ?? this.editingMessage,
      isOtherTyping: isOtherTyping ?? this.isOtherTyping,
    );
  }
}

class MessageThreadNotifier extends StateNotifier<MessageThreadState> {
  MessageThreadNotifier(this._repository, this._conversationId)
    : super(const MessageThreadState());

  static const int _pageSize = AppConstants.defaultPageSize;
  final MessageRepository _repository;
  final int _conversationId;
  bool _isFetching = false;
  Timer? _typingStatusTimer;

  Future<void> load({bool refresh = false}) async {
    if (_isFetching && !refresh) {
      return;
    }

    final existing = state.messages;
    final nextPage = refresh ? 1 : state.nextPage;

    if (refresh) {
      state = state.copyWith(
        isLoading: existing.isEmpty,
        isRefreshing: existing.isNotEmpty,
        isLoadingMore: false,
        hasMore: true,
        nextPage: 1,
        clearError: true,
      );
    } else if (existing.isEmpty) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(isLoadingMore: true, clearError: true);
    }

    _isFetching = true;

    final result = await _repository.getMessages(
      _conversationId,
      page: nextPage,
      limit: _pageSize,
    );

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          error: failure.message ?? 'Failed to load messages',
        );
      },
      (messages) {
        final merged = _mergeMessages(
          refresh ? <Message>[] : existing,
          messages,
        );

        final hasMore = messages.length >= _pageSize;
        state = state.copyWith(
          messages: merged,
          isLoading: false,
          isRefreshing: false,
          isLoadingMore: false,
          hasMore: hasMore,
          nextPage: hasMore ? nextPage + 1 : nextPage,
          clearError: true,
        );
        _startTypingStatusPolling();
      },
    );

    _isFetching = false;
  }

  Future<void> refresh() => load(refresh: true);

  Future<void> sendMessage(
    String content, {
    MessageType type = MessageType.text,
    int? replyToId,
    List<String>? attachmentPaths,
  }) async {
    final hasAttachments = attachmentPaths != null && attachmentPaths.isNotEmpty;
    if ((content.trim().isEmpty && !hasAttachments) || state.isSending) {
      return;
    }

    state = state.copyWith(isSending: true, clearError: true);

    final editingMessage = state.editingMessage;
    if (editingMessage != null) {
      final result = await _repository.updateMessage(editingMessage.id, content);
      result.fold(
        (failure) {
          state = state.copyWith(
            isSending: false,
            error: failure.message ?? 'Failed to update message',
          );
        },
        (message) {
          final updated = _mergeMessages(state.messages, [message]);
          state = state.copyWith(
            messages: updated,
            isSending: false,
            clearError: true,
            removeEditing: true,
            removeReply: true,
          );
        },
      );
      return;
    }

    final replyTarget = state.replyingTo?.id ?? replyToId;
    final result = await _repository.sendMessage(
      _conversationId,
      content,
      type: type,
      replyToId: replyTarget,
      attachmentPaths: attachmentPaths,
    );

    result.fold(
      (failure) {
        state = state.copyWith(
          isSending: false,
          error: failure.message ?? 'Failed to send message',
        );
      },
      (message) {
        final updated = _mergeMessages(state.messages, [message]);
        state = state.copyWith(
          messages: updated,
          isSending: false,
          clearError: true,
          removeReply: true,
        );
      },
    );
  }

  Future<void> markConversationRead() async {
    await _repository.markConversationAsRead(_conversationId);
  }

  Future<void> sendFiles(List<String> filePaths) async {
    if (state.isSending || filePaths.isEmpty) {
      return;
    }

    state = state.copyWith(
      isSending: true,
      clearError: true,
      removeReply: true,
      removeEditing: true,
    );

    for (final path in filePaths) {
      final uploadResult = await _repository.uploadAttachment(path);
      final remotePath = uploadResult.fold<String?>(
        (failure) {
          state = state.copyWith(
            isSending: false,
            error: failure.message ?? 'Failed to upload attachment',
          );
          return null;
        },
        (value) => value,
      );

      if (remotePath == null) {
        return;
      }

      final messageType = _mapMimeToMessageType(path);
      final sendResult = await _repository.sendMessage(
        _conversationId,
        p.basename(path),
        type: messageType,
        attachmentPaths: [remotePath],
      );

      final message = sendResult.fold<Message?>(
        (failure) {
          state = state.copyWith(
            isSending: false,
            error: failure.message ?? 'Failed to send attachment',
          );
          return null;
        },
        (value) => value,
      );

      if (message == null) {
        return;
      }

      state = state.copyWith(
        messages: _mergeMessages(state.messages, [message]),
        clearError: true,
      );
    }

    state = state.copyWith(isSending: false, clearError: true);
  }

  MessageType _mapMimeToMessageType(String path) {
    final mime = lookupMimeType(path) ?? 'application/octet-stream';
    if (mime.startsWith('image/')) {
      return MessageType.image;
    }
    if (mime.startsWith('video/')) {
      return MessageType.video;
    }
    if (mime.startsWith('audio/')) {
      return MessageType.audio;
    }
    return MessageType.file;
  }

  void startReply(Message message) {
    state = state.copyWith(
      replyingTo: message,
      removeEditing: true,
      clearError: true,
    );
  }

  void startEdit(Message message) {
    state = state.copyWith(
      editingMessage: message,
      removeReply: true,
      clearError: true,
    );
  }

  void cancelComposerAction() {
    state = state.copyWith(
      removeReply: true,
      removeEditing: true,
      clearError: true,
    );
  }

  Future<void> deleteMessage(Message message) async {
    if (state.isDeleting) {
      return;
    }

    state = state.copyWith(isDeleting: true, clearError: true);

    final result = await _repository.deleteMessage(message.id);

    result.fold(
      (failure) {
        state = state.copyWith(
          isDeleting: false,
          error: failure.message ?? 'Failed to delete message',
        );
      },
      (_) {
        final updated = state.messages
            .where((m) => !_isSameMessage(m, message))
            .toList();
        state = state.copyWith(
          messages: updated,
          isDeleting: false,
          clearError: true,
          removeReply: state.replyingTo != null &&
              _isSameMessage(state.replyingTo!, message),
          removeEditing: state.editingMessage != null &&
              _isSameMessage(state.editingMessage!, message),
        );
      },
    );
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  List<Message> _mergeMessages(List<Message> existing, List<Message> incoming) {
    final map = <String, Message>{};

    for (final message in existing) {
      final key = message.localId ?? 'server_${message.id}';
      map[key] = message;
    }

    for (final message in incoming) {
      final key = message.localId ?? 'server_${message.id}';
      map[key] = message;
    }

    final items = map.values.toList();
    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> sendTypingStatus(bool isTyping) async {
    final result = await _repository.sendTypingStatus(
      _conversationId,
      isTyping,
    );
    result.fold((_) {}, (_) {});
  }

  void _startTypingStatusPolling() {
    _typingStatusTimer ??= Timer.periodic(const Duration(seconds: 8), (_) async {
      final result = await _repository.fetchTypingStatus(_conversationId);
      result.fold(
        (_) {},
        (isTyping) {
          if (state.isOtherTyping != isTyping) {
            state = state.copyWith(isOtherTyping: isTyping);
          }
        },
      );
    });
  }

  @override
  void dispose() {
    _typingStatusTimer?.cancel();
    super.dispose();
  }

  bool _isSameMessage(Message a, Message b) {
    if (a.id > 0 && b.id > 0) {
      return a.id == b.id;
    }
    if (a.localId != null && b.localId != null) {
      return a.localId == b.localId;
    }
    return false;
  }
}

final messageThreadProvider = StateNotifierProvider.autoDispose
    .family<MessageThreadNotifier, MessageThreadState, int>((
      ref,
      conversationId,
    ) {
      final repository = ref.watch(_messageRepositoryProvider);
      final notifier = MessageThreadNotifier(repository, conversationId);
      notifier.load();
      return notifier;
    });
