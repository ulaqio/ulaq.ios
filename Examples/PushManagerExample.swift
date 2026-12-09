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

  /// Firebase Messaging 13+ FID mode callback (`messaging(_:didReceiveRegistration:)`).
  func onFidRegistered(_ installationId: String) {
    UlaqCore.syncFid(installationId)
  }

  /// Legacy FCM token callback (`messaging(_:didReceiveRegistrationToken:)`)
  /// during Google's migration window.
  func onFcmTokenReceived(_ fcmToken: String) {
    UlaqCore.syncRegistration(fcmToken)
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
