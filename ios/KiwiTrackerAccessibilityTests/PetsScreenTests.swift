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

  // Covers: PET-015
  @MainActor func testReadsTheAddPetCardAsAddAnotherPetAtTheStandardTextSize() {
    assertAddPetCardLabel(at: .standard)
  }

  // Covers: PET-015
  @MainActor func testReadsTheAddPetCardAsAddAnotherPetAtTheLargestAccessibilityTextSize() {
    assertAddPetCardLabel(at: .largestAccessibility)
  }

  // Covers: PET-032
  @MainActor func testReadsSelectorCardsByNameWithSelectedAtTheStandardTextSize() {
    assertSelectorCardLabels(at: .standard)
  }

  // Covers: PET-032
  @MainActor func testReadsSelectorCardsByNameWithSelectedAtTheLargestAccessibilityTextSize() {
    assertSelectorCardLabels(at: .largestAccessibility)
  }

  // Covers: PHOTO-025
  @MainActor func testReadsThePhotoAndThePawWithThePetsNameAtTheStandardTextSize() {
    assertPhotoLabels(at: .standard)
  }

  // Covers: PHOTO-025
  @MainActor func testReadsThePhotoAndThePawWithThePetsNameAtTheLargestAccessibilityTextSize() {
    assertPhotoLabels(at: .largestAccessibility)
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

  @MainActor private func assertAddPetCardLabel(at size: TextSize) {
    let app = openPets(at: size)
    XCTAssert(app.buttons["Add another pet"].waitForExistence(timeout: 10))
  }

  /// Kiwi, the first Pet, is selected by default; Luna isn't.
  @MainActor private func assertSelectorCardLabels(at size: TextSize) {
    let app = openPets(at: size)
    let kiwi = app.buttons["Kiwi"]
    let luna = app.buttons["Luna"]
    XCTAssert(kiwi.waitForExistence(timeout: 10))
    XCTAssert(luna.exists)
    XCTAssert(kiwi.isSelected)
    XCTAssertFalse(luna.isSelected)
  }

  /// Kiwi has a photo; Luna shows the paw.
  @MainActor private func assertPhotoLabels(at size: TextSize) {
    let app = openPets(at: size)
    XCTAssert(app.images["Kiwi photo"].waitForExistence(timeout: 10))
    XCTAssert(app.images["Luna avatar"].exists)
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
