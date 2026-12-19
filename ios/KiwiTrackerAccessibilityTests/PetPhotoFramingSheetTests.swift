import XCTest

final class PetPhotoFramingSheetTests: XCTestCase {
  // Covers: PHOTO-036
  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try open(at: .standard).auditScreen(at: .standard)
  }

  // Covers: PHOTO-036
  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try open(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  /// The sheet on the fixture photo, once the photo shows.
  @MainActor private func open(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication.launchedOnFixtures(.petPhotoFraming, at: size)
    XCTAssert(app.descendants(matching: .any)["Photo"].waitForExistence(timeout: 10))
    return app
  }
}
