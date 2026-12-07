# Changelog

## 1.0.0

- Initial standalone release of `UlaqCore` for Swift Package Manager and CocoaPods.
- Native Apple OS metadata collection (`brand`, `model`, `osVersion`, `appVersion`, `appVersionCode`, `isEmulator`, `debugMode`) with zero UIKit or third-party dependencies.
- Shared App Group (`group.<mainBundleId>`) support for Notification Service Extensions (NSE).
- HMAC-SHA256 signed `/hi` and `/n/<nid>` receipts with 24-hour hello deduplication and 48-hour disk retry queue.
- `identify()` / `logout()` multi-device `userId` binding and `isTestDevice` flag.
