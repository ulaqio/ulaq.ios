# Changelog

## 1.3.0

- Added silent notification recall support (`isRecallNotification`, `cancelNotification`, `handleBackgroundNotification`) in both main app and Notification Service Extension (`NSE`) targets.
- Added granular `UlaqForegroundOptions` (`enabled`, `alert`, `sound`, `badge`) and `foregroundPresentationOptions(for:)` alongside `setShowForegroundNotifications(_:)`.
- Aligned `nid` validation (`^[A-Za-z0-9._:-]{1,128}$`, rejecting `.` and `..`) across all SDKs and backend endpoints.

## 1.2.0

- Added automatic non-destructive cold-start open tracking via `UIApplicationDidFinishLaunchingNotification` and `UlaqCore.handleNotificationResponse(_:completion:)` (ignoring `UNNotificationDismissActionIdentifier`).
- Extended `extractNid` to parse direct `nid`, nested `data.nid`, and JSON `payload` strings from local notification plugins.
- Added 48-hour persistent App Group receipt deduplication (`ulaq.sent_receipts`) to prevent duplicate `delivered`/`opened` requests across NSE, lifecycle hooks, and host callbacks.
- Made NSE delivery receipt jitter Low Power Mode–aware (`0s` in Low Power Mode, `0..2s` normal) to improve delivery receipt completion rate.

## 1.1.1

- Accepted 11-character legacy Firebase Instance IDs alongside 22-character FIDs in `UlaqClient.isFid(_:)` / `UlaqCore.isFid(_:)`.

## 1.1.0

- Added full **Firebase Installation ID (FID)** support alongside legacy FCM registration tokens during Google's migration period (logs a diagnostic reminder when `FirebaseMessagingInstallationIdEnabled` is missing from `Info.plist`).
- Added `UlaqCore.syncFid(_:)`, `UlaqCore.syncRegistration(_:)`, `UlaqCore.isFid(_:)`, `UlaqCore.isFidEnabled()`, and `fid:` parameter on `UlaqCore.configure(...)` / `UlaqClient.hello(...)`.
- Marked `UlaqCore.syncToken(_:)` / `UlaqClient.syncToken(_:)` as deprecated while keeping full compatibility for both legacy FCM tokens and FIDs.
- `/hi` payload automatically emits `"fid"` for 22-character FIDs and `"token"` for legacy FCM registration tokens.

## 1.0.0

- Initial standalone release of `UlaqCore` for Swift Package Manager and CocoaPods.
- Native Apple OS metadata collection (`brand`, `model`, `osVersion`, `appVersion`, `appVersionCode`, `isEmulator`, `debugMode`) with zero UIKit or third-party dependencies.
- Shared App Group (`group.<mainBundleId>`) support for Notification Service Extensions (NSE).
- HMAC-SHA256 signed `/hi` and `/n/<nid>` receipts with 24-hour hello deduplication and 48-hour disk retry queue.
- `identify()` / `logout()` multi-device `userId` binding and `isTestDevice` flag.
