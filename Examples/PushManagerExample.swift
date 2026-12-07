import Foundation
import UserNotifications
import UlaqCore

/// Example host-app integration helper for UlaqCore.
final class PushManagerExample: NSObject, UNUserNotificationCenterDelegate {
  func start() {
    #if DEBUG
    let isDebug = true
    #else
    let isDebug = false
    #endif

    let clientId = UlaqCore.configure(
      projectId: "YOUR_PROJECT_ID",
      statsKey: "YOUR_STATS_KEY",
      isTestDevice: isDebug,
      enableLogs: isDebug
    )
    print("Ulaq clientId: \(clientId)")
  }

  func onFcmTokenReceived(_ fcmToken: String) {
    UlaqClient.hello(token: fcmToken)
  }

  func onUserSignedIn(userId: String) {
    UlaqCore.identify(userId)
  }

  func onUserSignedOut() {
    UlaqCore.logout()
  }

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
