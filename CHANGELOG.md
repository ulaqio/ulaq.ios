# Changelog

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
