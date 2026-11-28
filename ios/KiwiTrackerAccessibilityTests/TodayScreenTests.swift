import XCTest

final class TodayScreenTests: XCTestCase {
  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try auditToday(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try auditToday(at: .largestAccessibility)
  }

  @MainActor private func auditToday(at size: TextSize) throws {
    let app = XCUIApplication.launchedOnFixtures(at: size)

    XCTAssert(app.navigationBars.firstMatch.waitForExistence(timeout: 10))
    try app.performAccessibilityAudit()
  }
}
