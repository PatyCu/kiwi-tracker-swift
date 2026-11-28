import XCTest

extension XCUIApplication {
  /// Runs the accessibility audit on the screen shown. Contrast is measured from a screenshot, so
  /// an element partly under the tab bar or the keyboard, or past the screen's edge, is measured
  /// against them rather than the screen's own colors; its contrast issues are left out.
  func auditScreen() throws {
    var shown = windows.firstMatch.frame
    for cover in [tabBars.firstMatch, keyboards.firstMatch] where cover.exists {
      shown.size.height = min(shown.height, cover.frame.minY - shown.minY)
    }
    try performAccessibilityAudit { issue in
      guard issue.auditType == .contrast, let element = issue.element else { return false }
      return !shown.contains(element.frame)
    }
  }
}
