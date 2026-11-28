import XCTest

final class SettingsScreenTests: XCTestCase {
  // Covers: SET-008
  @MainActor func testReadsTheAppearanceOptionsAsOneChoiceAtTheStandardTextSize() {
    assertAppearanceIsOneChoice(at: .standard)
  }

  // Covers: SET-008
  @MainActor func testReadsTheAppearanceOptionsAsOneChoiceAtTheLargestAccessibilityTextSize() {
    assertAppearanceIsOneChoice(at: .largestAccessibility)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try openSettings(at: .standard).auditScreen(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try openSettings(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  /// The options are one group whose choices are its buttons, the chosen one selected, and the
  /// selection follows a new choice.
  @MainActor private func assertAppearanceIsOneChoice(at size: TextSize) {
    let app = openSettings(at: size)
    let appearance = app.otherElements["Appearance"]
    XCTAssert(appearance.waitForExistence(timeout: 10))
    let options = appearance.buttons
    let selected = options.matching(NSPredicate(format: "isSelected == true"))
    XCTAssertEqual(selected.count, 1)
    XCTAssert(options["System"].isSelected)
    options["Dark"].tap()
    XCTAssertEqual(selected.count, 1)
    XCTAssert(options["Dark"].isSelected)
  }

  @MainActor private func openSettings(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication.launchedOnFixtures(at: size)
    let settingsTab = app.tabBars.buttons["Settings"]
    XCTAssert(settingsTab.waitForExistence(timeout: 10))
    settingsTab.tap()
    XCTAssert(app.navigationBars["Settings"].waitForExistence(timeout: 10))
    return app
  }
}
