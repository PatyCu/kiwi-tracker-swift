import XCTest

final class NoHouseholdScreenTests: XCTestCase {
  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try auditNoHousehold(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try auditNoHousehold(at: .largestAccessibility)
  }

  @MainActor private func auditNoHousehold(at size: TextSize) throws {
    let app = XCUIApplication.launchedOnFixtures(.noHousehold, at: size)
    XCTAssert(app.buttons["Check again"].waitForExistence(timeout: 10))
    try app.auditScreen(at: size)
  }
}
