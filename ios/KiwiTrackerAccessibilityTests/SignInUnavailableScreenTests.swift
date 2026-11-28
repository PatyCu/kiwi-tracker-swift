import XCTest

final class SignInUnavailableScreenTests: XCTestCase {
  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try auditSignInUnavailable(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try auditSignInUnavailable(at: .largestAccessibility)
  }

  @MainActor private func auditSignInUnavailable(at size: TextSize) throws {
    let app = XCUIApplication.launchedOnFixtures(.signInUnavailable, at: size)
    XCTAssert(app.staticTexts["Sign-in is not available"].waitForExistence(timeout: 10))
    try app.auditScreen(at: size)
  }
}
