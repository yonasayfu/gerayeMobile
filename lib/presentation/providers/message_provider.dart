import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';

final _messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return getIt<MessageRepository>();
});

class ConversationListState {
  final List<Conversation> conversations;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasMore;
  final int nextPage;
  final String? error;
  final String? searchQuery;

  const ConversationListState({
    this.conversations = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.nextPage = 1,
    this.error,
    this.searchQuery,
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
  final bool hasMore;
  final int nextPage;
  final String? error;

  const MessageThreadState({
    this.messages = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.isSending = false,
    this.hasMore = true,
    this.nextPage = 1,
    this.error,
  });

  bool get isInitialLoading => isLoading && messages.isEmpty;
  bool get showEmpty => !isLoading && messages.isEmpty && error == null;

  MessageThreadState copyWith({
    List<Message>? messages,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? isSending,
    bool? hasMore,
    int? nextPage,
    String? error,
    bool clearError = false,
  }) {
    return MessageThreadState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSending: isSending ?? this.isSending,
      hasMore: hasMore ?? this.hasMore,
      nextPage: nextPage ?? this.nextPage,
      error: clearError ? null : (error ?? this.error),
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
      },
    );

    _isFetching = false;
  }

  Future<void> refresh() => load(refresh: true);

  Future<void> sendMessage(
    String content, {
    MessageType type = MessageType.text,
    int? replyToId,
  }) async {
    if (content.trim().isEmpty || state.isSending) {
      return;
    }

    state = state.copyWith(isSending: true, clearError: true);

    final result = await _repository.sendMessage(
      _conversationId,
      content,
      type: type,
      replyToId: replyToId,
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
        );
      },
    );
  }

  Future<void> markConversationRead() async {
    await _repository.markConversationAsRead(_conversationId);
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
