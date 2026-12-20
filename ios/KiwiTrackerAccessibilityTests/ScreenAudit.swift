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
    var failed = false
    // Contrast is audited on its own: audited with every other kind, its issues come with no
    // element, so the rule for what's under the tab bar or the keyboard can't apply to them.
    for types in [XCUIAccessibilityAuditType.contrast, .all.subtracting(.contrast)] {
      try performAccessibilityAudit(for: types) { issue in
        if !Self.isLeftOut(issue, at: size, shown: shown, navigationButtons: navigationButtons) {
          // Fails here rather than in the audit, whose failure names only the kind of issue.
          XCTFail(Self.describe(issue))
          failed = true
        }
        return true
      }
    }
    // Some issues come with no element, so the screen shows where they are; `make test-a11y`
    // exports it.
    if failed {
      let screen = XCTAttachment(screenshot: screenshot())
      screen.name = "Audit failure"
      screen.lifetime = .keepAlways
      XCTContext.runActivity(named: "Failed accessibility audit") { $0.add(screen) }
    }
  }

  private static func isLeftOut(
    _ issue: XCUIAccessibilityAuditIssue, at size: TextSize, shown: CGRect,
    navigationButtons: [CGRect]
  ) -> Bool {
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

  /// The issue with the element it's on, so a failure says what to fix.
  private static func describe(_ issue: XCUIAccessibilityAuditIssue) -> String {
    let place =
      issue.element.map { element in
        let name = [element.label, element.identifier].first { !$0.isEmpty } ?? "unlabelled"
        return "\(element.elementType) \"\(name)\" at \(element.frame)"
      } ?? "no element"
    return "\(issue.compactDescription) on \(place): \(issue.detailedDescription)"
  }
}
