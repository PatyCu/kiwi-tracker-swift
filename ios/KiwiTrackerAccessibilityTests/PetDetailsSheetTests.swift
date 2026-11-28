import XCTest

final class PetDetailsSheetTests: XCTestCase {
  @MainActor func testPassesTheAccessibilityAuditWhenAddingAtTheStandardTextSize() throws {
    try openAdding(at: .standard).auditScreen(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditWhenAddingAtTheLargestAccessibilityTextSize()
    throws
  {
    try openAdding(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  @MainActor func testPassesTheAccessibilityAuditWhenEditingAtTheStandardTextSize() throws {
    try openEditing(at: .standard).auditScreen(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditWhenEditingAtTheLargestAccessibilityTextSize()
    throws
  {
    try openEditing(at: .largestAccessibility).auditScreen(at: .largestAccessibility)
  }

  /// The sheet opened from the "Add pet" card, with its photo button shown.
  @MainActor private func openAdding(at size: TextSize) -> XCUIApplication {
    let app = openPets(at: size)
    let addCard = app.buttons["Add another pet"]
    XCTAssert(addCard.waitForExistence(timeout: 10))
    addCard.tap()
    XCTAssert(app.buttons["Add photo"].waitForExistence(timeout: 10))
    return app
  }

  /// The sheet opened on Kiwi, the fixture Pet with a stored photo, once the photo shows.
  @MainActor private func openEditing(at size: TextSize) -> XCUIApplication {
    let app = openPets(at: size)
    let edit = app.buttons["Edit Kiwi"]
    XCTAssert(edit.waitForExistence(timeout: 10))
    edit.tap()
    XCTAssert(app.buttons["Change photo"].waitForExistence(timeout: 10))
    return app
  }

  @MainActor private func openPets(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication.launchedOnFixtures(at: size)
    let petsTab = app.tabBars.buttons["Pets"]
    XCTAssert(petsTab.waitForExistence(timeout: 10))
    petsTab.tap()
    return app
  }
}
