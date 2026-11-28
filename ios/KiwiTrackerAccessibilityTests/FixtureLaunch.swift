import XCTest

/// The Dynamic Type sizes every screen is audited at.
enum TextSize: String {
  case standard = "UICTContentSizeCategoryL"
  case largestAccessibility = "UICTContentSizeCategoryAccessibilityXXXL"
}

extension XCUIApplication {
  /// The app signed in on the in-memory fixture stores, with text at `size`, on Today.
  static func launchedOnFixtures(at size: TextSize) -> XCUIApplication {
    let app = XCUIApplication()
    // KiwiTrackerApp reads "-KiwiFixtures" in DEBUG builds.
    app.launchArguments = ["-KiwiFixtures", "-UIPreferredContentSizeCategoryName", size.rawValue]
    app.launch()
    return app
  }
}
