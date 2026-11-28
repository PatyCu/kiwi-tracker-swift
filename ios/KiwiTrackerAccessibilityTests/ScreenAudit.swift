import XCTest

extension XCUIApplication {
  /// Runs the accessibility audit on the screen shown at `size`, leaving out what it reports that
  /// isn't the screen's own:
  /// - Contrast of an element partly under the tab bar or the keyboard, or past the screen's
  ///   edge: it's measured from a screenshot, so against them rather than the screen's colors.
  /// - At the standard size, clipping and partial Dynamic Type: these predict larger sizes, and
  ///   misreport rows by where they sit in a `Form`; the largest size is audited for real.
  /// - Clipping in a text field: a field keeps its text on one line and scrolls it, so a long
  ///   text or placeholder is reported as clipped. Clipping with no element names nothing to fix.
  /// - A navigation bar's buttons: iOS caps their size and shows them in the Large Content
  ///   Viewer instead, and their contrast is measured against the glass behind them.
  func auditScreen(at size: TextSize) throws {
    var shown = windows.firstMatch.frame
    for cover in [tabBars.firstMatch, keyboards.firstMatch] where cover.exists {
      shown.size.height = min(shown.height, cover.frame.minY - shown.minY)
    }
    let navigationButtons = navigationBars.buttons.allElementsBoundByIndex.map(\.frame)
    try performAccessibilityAudit { issue in
      let predictsLargerSizes = [.textClipped, .dynamicType].contains(issue.auditType)
      if size == .standard && predictsLargerSizes { return true }
      guard let element = issue.element else { return issue.auditType == .textClipped }
      let isNavigationButton = navigationButtons.contains(element.frame)
      switch issue.auditType {
      case .contrast: return isNavigationButton || !shown.contains(element.frame)
      case .textClipped: return [.textField, .secureTextField].contains(element.elementType)
      case .dynamicType: return isNavigationButton
      default: return false
      }
    }
  }
}
