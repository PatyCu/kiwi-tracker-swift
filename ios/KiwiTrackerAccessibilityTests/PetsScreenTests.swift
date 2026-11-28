import XCTest

final class PetsScreenTests: XCTestCase {
  // Covers: PET-036
  @MainActor func testShowsTheSelectedPetsOverviewInOrderAtTheStandardTextSize() {
    assertOverviewOrder(at: .standard)
  }

  // Covers: PET-036
  @MainActor func testShowsTheSelectedPetsOverviewInOrderAtTheLargestAccessibilityTextSize() {
    assertOverviewOrder(at: .largestAccessibility)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheStandardTextSize() throws {
    try auditPets(at: .standard)
  }

  @MainActor func testPassesTheAccessibilityAuditAtTheLargestAccessibilityTextSize() throws {
    try auditPets(at: .largestAccessibility)
  }

  /// The Overview section, then Up next, then the activity, from top to bottom.
  @MainActor private func assertOverviewOrder(at size: TextSize) {
    let app = openPets(at: size)
    let overview = app.staticTexts["Overview"]
    let upNext = app.staticTexts["Up next"]
    let activity = app.descendants(matching: .any)["PetOverview.activity"]

    XCTAssert(overview.waitForExistence(timeout: 10))
    XCTAssert(upNext.exists)
    XCTAssert(activity.exists)
    XCTAssertLessThan(overview.frame.minY, upNext.frame.minY)
    XCTAssertLessThan(upNext.frame.minY, activity.frame.minY)
  }

  @MainActor private func auditPets(at size: TextSize) throws {
    let app = openPets(at: size)

    XCTAssert(app.staticTexts["Overview"].waitForExistence(timeout: 10))
    try app.auditScreen(at: size)
  }

  @MainActor private func openPets(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication.launchedOnFixtures(at: size)
    let petsTab = app.tabBars.buttons["Pets"]
    XCTAssert(petsTab.waitForExistence(timeout: 10))
    petsTab.tap()
    return app
  }
}
