# Push Notification Pipeline

## Overview
Mobile push notifications are delivered through Firebase Cloud Messaging (FCM). The flow is:

1. **Device registration**
   - Mobile app requests an FCM token (`NotificationService._getFCMToken`).
   - Token is POSTed to `/api/v1/push-tokens` along with platform/device name.
   - Laravel stores tokens in `push_tokens` table (one per device/user).

2. **Notification broadcasting**
   - Laravel dispatches notifications via standard `Notification` classes.
   - `SendPushNotificationListener` listens to `NotificationSent` and, when a notification exposes `toPush()`, sends payload to FCM using `PushNotificationService`.
   - Email/database channels continue to work unchanged.

3. **Delivery to device**
   - FCM pushes arrive at the Flutter app.
   - `NotificationService` displays a local notification and emits events for in-app handling.

4. **Token cleanup**
   - Logout deletes the token via `DELETE /api/v1/push-tokens`.
   - On launch, refreshed tokens are re-synced with the backend.

## Required Config
- `.env` must contain `FCM_SERVER_KEY` (server key from Firebase console).
- `config/services.php` references the key under `services['fcm']['server_key']`.
- For staging/dev, key can be left blank to skip push delivery (logs a warning).

## Mobile Handling
- Notifications include `channel` and payload metadata; foreground messages trigger local notifications.
- App should parse `NotificationPayload` (ID, message, data) to deep-link into the relevant module.
- Ensure Android notification channels (`messages`, `general`) exist; iOS uses default settings.

## Extending Notifications
- Any Laravel `Notification` class can define a `toPush($notifiable)` method returning:
  ```php
  return [
      'title' => 'Title',
      'body' => 'Message body',
      'data' => [...],
      'channel' => 'general',
  ];
  ```
- Database payload stays the source of truth; `toPush()` can reuse `toArray()` for consistency.

## Key Files
- `routes/api.php` – push token routes.
- `app/Http/Controllers/Api/V1/PushTokenController.php` – store/delete tokens.
- `app/Services/Push/PushNotificationService.php` – FCM HTTP integration.
- `app/Listeners/SendPushNotificationListener.php` – hooks into `NotificationSent` events.
- `app/Notifications/*` – add `toPush()` to relevant notifications.
- `lib/core/notifications/notification_service.dart` – Flutter FCM handling.

_Last updated: 2025-10-11_
## Outstanding Actions
- [ ] Verify `/api/v1/push-tokens` is exposed in Laravel (`php artisan route:list --path=push-tokens`).
- [ ] Provision FCM server key per environment (.env, Laravel Cloud secret).
- [ ] Ensure queue workers process `NotificationSent` events (Supervisord/Horizon).
- [ ] End-to-end test: login from device, trigger Laravel notification, confirm toast & deep link.
- [ ] Document personas + notification types in release QA matrix.

