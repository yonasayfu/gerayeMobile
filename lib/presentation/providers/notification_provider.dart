import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/analytics/analytics_service.dart';
import '../../core/di/injection.dart';
import '../../core/notifications/notification_service.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/healthcare_repository.dart';

part 'notification_provider.g.dart';

// Notification state class
class NotificationState {
  final List<NotificationPayload> notifications;
  final bool hasPermission;
  final String? fcmToken;
  final bool isInitialized;
  final int unreadCount;

  const NotificationState({
    this.notifications = const [],
    this.hasPermission = false,
    this.fcmToken,
    this.isInitialized = false,
    this.unreadCount = 0,
  });

  NotificationState copyWith({
    List<NotificationPayload>? notifications,
    bool? hasPermission,
    String? fcmToken,
    bool? isInitialized,
    int? unreadCount,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      hasPermission: hasPermission ?? this.hasPermission,
      fcmToken: fcmToken ?? this.fcmToken,
      isInitialized: isInitialized ?? this.isInitialized,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

// Notification provider
@riverpod
class Notification extends _$Notification {
  late final NotificationService _notificationService;
  StreamSubscription? _notificationSubscription;
  StreamSubscription? _tokenSubscription;

  @override
  NotificationState build() {
    _notificationService = getIt<NotificationService>();
    _initializeNotifications();
    return const NotificationState();
  }

  Future<void> _initializeNotifications() async {
    try {
      // Initialize notification service
      await _notificationService.initialize();

      // Get initial state
      final hasPermission = await _notificationService.hasNotificationPermission();
      final fcmToken = await _notificationService.getFCMToken();
      final storedNotifications = await _notificationService.getStoredNotifications();

      state = state.copyWith(
        hasPermission: hasPermission,
        fcmToken: fcmToken,
        notifications: storedNotifications,
        unreadCount: storedNotifications.length,
        isInitialized: true,
      );

      await _loadRemoteNotifications();

      // Listen to new notifications
      _notificationSubscription = _notificationService.notificationStream.listen(
        _handleNewNotification,
      );

      // Listen to token updates
      _tokenSubscription = _notificationService.tokenStream.listen(
        (token) {
          state = state.copyWith(fcmToken: token);
        },
      );
    } catch (e) {
      print('Error initializing notifications: $e');
      state = state.copyWith(isInitialized: true);
    }
  }

  void _handleNewNotification(NotificationPayload notification) {
    final updatedNotifications = [notification, ...state.notifications];
    state = state.copyWith(
      notifications: updatedNotifications,
      unreadCount: state.unreadCount + 1,
    );

    getIt<AnalyticsService>().logEvent(
      'notification_received',
      params: {'notification_id': notification.id},
    );
  }

  Future<void> _loadRemoteNotifications() async {
    final repository = getIt<HealthcareRepository>();
    final result = await repository.getNotifications(page: 1, perPage: 20);

    result.fold(
      (failure) => null,
      (pagination) {
        final remotePayloads = pagination.data
            .map((model) => _toPayload(model))
            .toList();

        final merged = <String, NotificationPayload>{
          for (final notification in remotePayloads) notification.id: notification,
        };

        for (final notification in state.notifications) {
          merged.putIfAbsent(notification.id, () => notification);
        }

        final notifications = merged.values.toList()
          ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));

        final unread = notifications.where((notification) => notification.readAt == null).length;

        state = state.copyWith(
          notifications: notifications,
          unreadCount: unread,
        );

        getIt<AnalyticsService>().logEvent(
          'notifications_refresh',
          params: {'count': notifications.length, 'unread': unread},
        );
      },
    );
  }

  Future<void> markAsRead(String notificationId) async {
    final repository = getIt<HealthcareRepository>();
    final id = int.tryParse(notificationId);
    if (id == null) return;

    final result = await repository.markNotificationAsRead(id);
    result.fold(
      (failure) => null,
      (_) {
        final updatedNotifications = state.notifications.map((notification) {
          if (notification.id == notificationId) {
            return notification.copyWith(readAt: DateTime.now());
          }
          return notification;
        }).toList();

        final unread = updatedNotifications.where((notification) => notification.readAt == null).length;

        state = state.copyWith(
          notifications: updatedNotifications,
          unreadCount: unread,
        );
      },
    );
  }

  Future<void> markAllAsRead() async {
    final updatedNotifications = state.notifications
        .map((notification) => notification.copyWith(readAt: DateTime.now()))
        .toList();

    state = state.copyWith(
      notifications: updatedNotifications,
      unreadCount: 0,
    );
  }

  Future<void> clearNotification(String notificationId) async {
    final updatedNotifications = state.notifications
        .where((notification) => notification.id != notificationId)
        .toList();
    final unread = updatedNotifications.where((notification) => notification.readAt == null).length;

    state = state.copyWith(
      notifications: updatedNotifications,
      unreadCount: unread,
    );
  }

  Future<void> clearAllNotifications() async {
    await _notificationService.clearStoredNotifications();
    await _notificationService.cancelAllNotifications();
    
    state = state.copyWith(
      notifications: [],
      unreadCount: 0,
    );
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    String type = 'general',
  }) async {
    await _notificationService.showLocalNotification(
      title: title,
      body: body,
      payload: payload,
      type: type,
    );
  }

  Future<void> requestPermission() async {
    // Re-initialize to request permissions
    await _initializeNotifications();
  }

  Future<void> refreshNotifications() async {
    await _loadRemoteNotifications();
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    _tokenSubscription?.cancel();
    super.dispose();
  }

  NotificationPayload _toPayload(NotificationModel model) {
    return NotificationPayload(
      id: model.id.toString(),
      title: model.title ?? '',
      body: model.body ?? '',
      data: model.data,
      receivedAt: model.createdAt,
      readAt: model.readAt,
    );
  }
}

// FCM Token provider
@riverpod
Future<String?> fcmToken(FcmTokenRef ref) async {
  final notificationService = getIt<NotificationService>();
  return await notificationService.getFCMToken();
}

// Notification permission provider
@riverpod
Future<bool> notificationPermission(NotificationPermissionRef ref) async {
  final notificationService = getIt<NotificationService>();
  return await notificationService.hasNotificationPermission();
}

// Unread notifications count provider
@riverpod
int unreadNotificationsCount(UnreadNotificationsCountRef ref) {
  final notificationState = ref.watch(notificationProvider);
  return notificationState.unreadCount;
}

// Recent notifications provider (last 10)
@riverpod
List<NotificationPayload> recentNotifications(RecentNotificationsRef ref) {
  final notificationState = ref.watch(notificationProvider);
  return notificationState.notifications.take(10).toList();
}
