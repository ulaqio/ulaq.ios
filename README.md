# Ulaq iOS SDK (`UlaqCore`)

[![CI](https://github.com/ulaqio/ulaq.ios/actions/workflows/ci.yml/badge.svg)](https://github.com/ulaqio/ulaq.ios/actions/workflows/ci.yml)
[![Version](https://img.shields.io/badge/version-1.0.0-0ea5e9)](https://github.com/ulaqio/ulaq.ios/releases)
[![Platform](https://img.shields.io/badge/iOS-15.0%2B-22c55e)](https://developer.apple.com/ios/)
[![SPM](https://img.shields.io/badge/SPM-compatible-f97316)](Package.swift)
[![License: MIT](https://img.shields.io/badge/license-MIT-zinc)](LICENSE)

Official native iOS (Swift / Objective-C) SDK for **[Ulaq](https://ulaq.io)** — a self-managed Firebase Cloud Messaging (FCM) push control plane with zero vendor lock-in.

[Website](https://ulaq.io) · [Documentation](https://docs.ulaq.io) · [Live API Playground](https://playground.ulaq.io) · [Android SDK](https://github.com/ulaqio/ulaq.android) · [Flutter SDK](https://github.com/ulaqio/ulaq.flutter) · [Web SDK](https://github.com/ulaqio/ulaq.web)

---

## Features

- **Zero Dependencies:** Pure `Foundation` + `CommonCrypto` — zero UIKit or third-party dependencies, making it fast and safe inside memory-constrained Notification Service Extensions (NSE).
- **Terminated Background Delivery Receipts:** Shared App Group (`group.<mainBundleId>`) allows your NSE target to send HMAC-signed `delivered` receipts even when your app is closed.
- **Multi-Device `userId` Fan-out:** Bind logged-in users via `UlaqCore.identify()` and unlink cleanly via `UlaqCore.logout()`.
- **App Store Privacy Manifest:** Ships with `PrivacyInfo.xcprivacy` declaring `UserDefaults` (`CA92.1` and `1C8F.1`).
- **24h Deduplication & 48h Retry Queue:** Avoids redundant `/hi` traffic and persists failed receipts across offline periods.
- **QA Test Devices:** Toggle `isTestDevice: true` in debug/TestFlight builds for one-click targeting in the Ulaq console.

---

## Requirements

- **iOS 15.0+** · **Swift 5.9+**
- Firebase Messaging (`GoogleService-Info.plist`) configured in your host app

---

## Installation

### Swift Package Manager (Xcode)

1. In Xcode, open **File → Add Package Dependencies…**
2. Enter `https://github.com/ulaqio/ulaq.ios`
3. Add **`UlaqCore`** to your main app target (and optionally to your Notification Service Extension target).

Or in `Package.swift`:

```swift
dependencies: [
  .package(url: "https://github.com/ulaqio/ulaq.ios.git", from: "1.0.0"),
]
```

### CocoaPods (Legacy)

> **Note:** CocoaPods Trunk became read-only on December 2, 2026. Swift Package Manager is the recommended installation method. For existing CocoaPods projects, reference the repository tag directly:

```ruby
target 'MyApp' do
  pod 'UlaqCore', :git => 'https://github.com/ulaqio/ulaq.ios.git', :tag => '1.0.0'
end

# Optional: for background delivered receipts while app is terminated
target 'NotificationService' do
  use_frameworks!
  pod 'UlaqCore', :git => 'https://github.com/ulaqio/ulaq.ios.git', :tag => '1.0.0'
end
```

---

## Quickstart

### 1. Configure in `AppDelegate` & Track Opens

Find your **Project ID (PID)** under *Settings* and your **Stats Key** under *Keys → Stats Keys* in [ulaq.io](https://ulaq.io).

```swift
import UIKit
import UserNotifications
import FirebaseCore
import FirebaseMessaging
import UlaqCore

@main
final class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    Messaging.messaging().delegate = self
    UNUserNotificationCenter.current().delegate = self

    #if DEBUG
    let isDebug = true
    #else
    let isDebug = false
    #endif

    // Initialize Ulaq SDK (returns persistent lowercase clientId)
    UlaqCore.configure(
      projectId: "YOUR_PROJECT_ID",
      statsKey: "YOUR_STATS_KEY",
      isTestDevice: isDebug,
      enableLogs: isDebug
    )

    return true
  }

  // Sync FCM token whenever Firebase refreshes it
  func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
    guard let fcmToken else { return }
    UlaqClient.hello(token: fcmToken)
  }

  // Report opened receipt when the user taps a notification
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    UlaqCore.handleOpened(response.notification.request.content.userInfo) {
      completionHandler()
    }
  }
}
```

### 2. Multi-Device User Targeting (`userId`)

```swift
// Bind after user sign-in
UlaqCore.identify("user_42")

// Unlink on user sign-out
UlaqCore.logout()
```

### 3. Background Delivered Receipts via Notification Service Extension (Optional)

1. In Xcode, add the **App Groups** capability to **both** your main app target and your Notification Service Extension target using the exact identifier **`group.<mainBundleId>`** (e.g. `com.example.app` → `group.com.example.app`).
2. Link `UlaqCore` to the Notification Service Extension target.
3. Ensure your push payload includes `mutable-content: 1` and `data.nid` (Ulaq adds these automatically).

```swift
import UserNotifications
import UlaqCore

final class NotificationService: UNNotificationServiceExtension {
  override func didReceive(
    _ request: UNNotificationRequest,
    withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
  ) {
    let bestAttempt = (request.content.mutableCopy() as? UNMutableNotificationContent)
      ?? request.content

    // Invoke contentHandler inside completion so iOS keeps the extension alive
    UlaqCore.handleNotification(request.content.userInfo) {
      contentHandler(bestAttempt)
    }
  }
}
```

See the full sample files in [`Examples/`](Examples/).

---

## API Reference

| Method | Description |
|---|---|
| `UlaqCore.configure(projectId:statsKey:...)` | Persists credentials, collects native metadata, sends `/hi`, returns persistent `clientId`. |
| `UlaqClient.hello(token:)` | Syncs updated FCM token or device metadata (24h deduped). |
| `UlaqCore.identify(_:)` | Associates this device with `userId` (1..128 chars) and syncs `/hi`. |
| `UlaqCore.logout()` | Unlinks `userId` and syncs `/hi` with `"userId": ""`. |
| `UlaqCore.handleNotification(_:completion:)` | Reports `delivered` (`1`) receipt from APNs `userInfo` (ideal for NSE). |
| `UlaqCore.handleOpened(_:completion:)` | Reports `opened` (`2`) receipt from APNs `userInfo`. |
| `UlaqCore.setTestDevice(_:)` | Toggles QA test-device grouping in Ulaq Console and syncs `/hi`. |
| `UlaqCore.clientId()` | Returns the stable lowercase UUIDv4 install ID. |
| `UlaqCore.userId()` | Returns the currently bound `userId`, or `nil`. |

---

## Related Links

- **Documentation:** [https://docs.ulaq.io](https://docs.ulaq.io)
- **Live API Playground:** [https://playground.ulaq.io](https://playground.ulaq.io)
- **Console:** [https://ulaq.io](https://ulaq.io)
- **Other Official SDKs:** [Android](https://github.com/ulaqio/ulaq.android) · [Flutter](https://github.com/ulaqio/ulaq.flutter) · [Web](https://github.com/ulaqio/ulaq.web)

## License

MIT © [Ulaq](https://ulaq.io)
