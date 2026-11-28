import XCTest

final class SignInScreenTests: XCTestCase {
  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try openSignIn(at: .standard).auditScreen(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try openSignIn(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  @MainActor func testPassesTheAccessibilityAuditWithTheErrorAtTheStandardTextSize() throws {
    try failSignIn(at: .standard).auditScreen(at: .standard)
  }

  @MainActor
  func testPassesTheAccessibilityAuditWithTheErrorAtTheLargestAccessibilityTextSize() throws {
    try failSignIn(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  @MainActor private func openSignIn(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication.launchedOnFixtures(.signedOut, at: size)
    XCTAssert(app.textFields["Email"].waitForExistence(timeout: 10))
    return app
  }

  /// Signs in with credentials the fixture refuses, and waits for the error.
  @MainActor private func failSignIn(at size: TextSize) -> XCUIApplication {
    let app = openSignIn(at: size)
    let email = app.textFields["Email"]
    email.tap()
    email.typeText("alex@kiwi.test")
    let password = app.secureTextFields["Password"]
    password.tap()
    password.typeText("wrong-password")
    let textsBefore = app.staticTexts.count
    app.buttons["Sign in"].tap()
    let errorShown = NSPredicate { _, _ in app.staticTexts.count > textsBefore }
    wait(for: [XCTNSPredicateExpectation(predicate: errorShown, object: nil)], timeout: 10)
    return app
  }
}
