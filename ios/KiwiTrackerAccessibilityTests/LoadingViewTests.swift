import XCTest

final class LoadingViewTests: XCTestCase {
  // Covers: APP-012
  @MainActor func testIsReadAsLoadingAtTheStandardTextSize() {
    assertReadAsLoading(at: .standard)
  }

  // Covers: APP-012
  @MainActor func testIsReadAsLoadingAtTheLargestAccessibilityTextSize() {
    assertReadAsLoading(at: .largestAccessibility)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try openLoading(at: .standard).auditScreen(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try openLoading(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  @MainActor private func assertReadAsLoading(at size: TextSize) {
    let app = openLoading(at: size)
    XCTAssert(app.descendants(matching: .any)["Loading"].exists)
  }

  /// The app while the Household loads, once something has appeared.
  @MainActor private func openLoading(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication.launchedOnFixtures(.loadingHousehold, at: size)
    XCTAssert(app.windows.firstMatch.waitForExistence(timeout: 10))
    _ = app.descendants(matching: .any)["Loading"].waitForExistence(timeout: 10)
    return app
  }
}
