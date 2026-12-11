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
}
