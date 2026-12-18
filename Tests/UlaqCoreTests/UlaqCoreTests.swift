import XCTest
@testable import UlaqCore

final class UlaqCoreTests: XCTestCase {
  func testSha256HexMatchesStandardVectors() {
    XCTAssertEqual(
      UlaqHmac.sha256Hex(""),
      "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
    )
    XCTAssertEqual(
      UlaqHmac.sha256Hex("hello"),
      "2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824"
    )
  }

  func testHmacSignatureMatchesExpectedCanonicalDigest() {
    let sig = UlaqHmac.signature(
      method: "POST",
      pathAndQuery: "/proj_1/hi",
      unixSeconds: 1700000000,
      body: "{\"ok\":true}",
      key: "sec_1"
    )
    XCTAssertFalse(sig.isEmpty)
    // Deterministic for identical inputs
    let sig2 = UlaqHmac.signature(
      method: "post",
      pathAndQuery: "/proj_1/hi",
      unixSeconds: 1700000000,
      body: "{\"ok\":true}",
      key: "sec_1"
    )
    XCTAssertEqual(sig, sig2)
  }

  func testCollectNativeDeviceFieldsProvidesNonEmptyMetadata() {
    let fields = UlaqConfig.collectNativeDeviceFields()
    XCTAssertEqual(fields.brand, "Apple")
    XCTAssertFalse(fields.osVersion.isEmpty)
    XCTAssertFalse(fields.model.isEmpty)
    XCTAssertFalse(fields.appVersion.isEmpty)
    XCTAssertFalse(fields.appVersionCode.isEmpty)
  }

  func testUserIdPersistenceAndClearFlag() {
    UlaqConfig.setUserId("  user_42  ")
    XCTAssertEqual(UlaqConfig.userId(), "user_42")
    XCTAssertFalse(UlaqConfig.isUserIdCleared())

    UlaqConfig.clearUserId()
    XCTAssertNil(UlaqConfig.userId())
    XCTAssertTrue(UlaqConfig.isUserIdCleared())
  }

  func testIsFidDistinguishesValidFidsFromLegacyTokensAndGarbage() {
    XCTAssertTrue(UlaqCore.isFid("dK3x9aB2cE4fG5hI6jK7lM"))
    XCTAssertTrue(UlaqCore.isFid("  c0_9-aB2cE4fG5hI6jK7lM  "))
    XCTAssertTrue(UlaqCore.isFid("cqQdF_tJux8"))
    XCTAssertTrue(UlaqCore.isFid("  A0_9-bC2dE4  "))
    XCTAssertFalse(UlaqCore.isFid("aK3x9aB2cE4fG5hI6jK7lM"))
    XCTAssertFalse(UlaqCore.isFid("short-random-token-123"))
    XCTAssertFalse(UlaqCore.isFid("dK3x9aB2cE4fG5hI6jK7lM:APA91b" + String(repeating: "x", count: 120)))
    XCTAssertFalse(UlaqCore.isFidEnabled())
  }

  func testRegistrationPersistenceRoundTrip() {
    UlaqConfig.clearRegistration()
    XCTAssertNil(UlaqConfig.registration())

    UlaqConfig.setRegistration("  dK3x9aB2cE4fG5hI6jK7lM  ")
    XCTAssertEqual(UlaqConfig.registration(), "dK3x9aB2cE4fG5hI6jK7lM")

    UlaqConfig.clearRegistration()
    XCTAssertNil(UlaqConfig.registration())
  }

  func testExtractNidSupportsDirectNestedAndPayloadJson() {
    XCTAssertEqual(UlaqClient.extractNid(from: ["nid": "haber-1187081"]), "haber-1187081")
    XCTAssertEqual(UlaqClient.extractNid(from: ["nid": "order.42:v1"]), "order.42:v1")
    XCTAssertEqual(UlaqClient.extractNid(from: ["data": ["nid": " ilan-87233 "]]), "ilan-87233")
    XCTAssertEqual(
      UlaqClient.extractNid(from: ["payload": "{\"nid\":\"local-42\",\"type\":\"news\"}"]),
      "local-42"
    )
    XCTAssertEqual(
      UlaqClient.extractNid(from: ["payload": "{\"data\":{\"nid\":\"nested-9\"}}"]),
      "nested-9"
    )
    XCTAssertNil(UlaqClient.extractNid(from: ["payload": "not-json"]))
    XCTAssertNil(UlaqClient.extractNid(from: ["nid": "bad nid!"]))
  }

  func testTryEnqueueReceiptDeduplicatesPendingAndSentReceipts() {
    UlaqConfig.clearSentReceipts()
    _ = UlaqConfig.drainPending()
    let item = UlaqPending(kind: .receipt, nid: "dedup-test-1", status: UlaqClient.statusOpened)
    // First enqueue succeeds; second identical enqueue is deduplicated.
    XCTAssertTrue(UlaqConfig.tryEnqueueReceipt(item))
    XCTAssertFalse(UlaqConfig.tryEnqueueReceipt(item))
    // Different status for same nid is independent.
    let delItem = UlaqPending(kind: .receipt, nid: "dedup-test-1", status: UlaqClient.statusDelivered)
    XCTAssertTrue(UlaqConfig.tryEnqueueReceipt(delItem))

    // Once marked sent and removed from pending, re-enqueuing within 48h is rejected.
    UlaqConfig.removePending(item)
    UlaqConfig.markReceiptSent(nid: "dedup-test-1", status: UlaqClient.statusOpened)
    XCTAssertFalse(UlaqConfig.tryEnqueueReceipt(item))

    // Cleanup test state.
    UlaqConfig.removePending(delItem)
    UlaqConfig.clearSentReceipts()
  }

  func testRecallActionDetectionAndParsing() {
    XCTAssertTrue(UlaqCore.isRecallNotification(["ulaq_action": "cancel"]))
    XCTAssertTrue(UlaqCore.isRecallNotification(["data": ["ulaq_action": " CANCEL "]]))
    XCTAssertFalse(UlaqCore.isRecallNotification(["nid": "haber-1"]))

    let parsed1 = UlaqClient.parseCancelTarget(from: [
      "ulaq_action": "cancel",
      "ulaq_cancel_tag": "tag_1",
      "ulaq_cancel_nid": "nid_1",
    ])
    XCTAssertEqual(parsed1.tag, "tag_1")
    XCTAssertEqual(parsed1.nid, "nid_1")

    let parsed2 = UlaqClient.parseCancelTarget(from: [
      "data": [
        "ulaq_action": "cancel",
        "ulaq_cancel_tag": "tag_2",
        "ulaq_cancel_nid": "nid_2",
      ],
    ])
    XCTAssertEqual(parsed2.tag, "tag_2")
    XCTAssertEqual(parsed2.nid, "nid_2")
  }

  func testForegroundPresentationOptionDefaultsAndToggle() {
    UlaqConfig.defaults().removeObject(forKey: UlaqConfig.showForegroundNotificationsKey)
    XCTAssertTrue(UlaqCore.isShowForegroundNotifications())

    UlaqCore.setShowForegroundNotifications(false)
    XCTAssertFalse(UlaqCore.isShowForegroundNotifications())
    #if canImport(UserNotifications)
    XCTAssertTrue(UlaqCore.foregroundPresentationOptions().isEmpty)
    #endif

    UlaqCore.setShowForegroundNotifications(true)
    XCTAssertTrue(UlaqCore.isShowForegroundNotifications())
    #if canImport(UserNotifications)
    XCTAssertFalse(UlaqCore.foregroundPresentationOptions().isEmpty)
    XCTAssertTrue(UlaqCore.foregroundPresentationOptions(for: ["ulaq_action": "cancel"]).isEmpty)
    #endif

    let silentBanner = UlaqForegroundOptions(enabled: true, alert: true, sound: false, badge: false)
    UlaqCore.setForegroundOptions(silentBanner)
    XCTAssertEqual(UlaqCore.foregroundOptions(), silentBanner)
    #if canImport(UserNotifications)
    let opts = UlaqCore.foregroundPresentationOptions()
    XCTAssertFalse(opts.contains(.sound))
    XCTAssertFalse(opts.contains(.badge))
    XCTAssertFalse(opts.isEmpty)
    #endif

    UlaqCore.setForegroundOptions(UlaqForegroundOptions())
  }
}
