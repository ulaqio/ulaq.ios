import Foundation
import UserNotifications
import UlaqCore

/// Example Notification Service Extension target.
/// Enable App Group `group.<mainBundleId>` on both your host app and NSE target.
final class NotificationServiceExample: UNNotificationServiceExtension {
  override func didReceive(
    _ request: UNNotificationRequest,
    withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
  ) {
    let bestAttempt = (request.content.mutableCopy() as? UNMutableNotificationContent)
      ?? request.content

    UlaqCore.handleNotification(request.content.userInfo) {
      contentHandler(bestAttempt)
    }
  }
}
