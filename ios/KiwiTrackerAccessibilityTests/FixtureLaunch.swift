import XCTest

/// The Dynamic Type sizes every screen is audited at.
enum TextSize: String {
  case standard = "UICTContentSizeCategoryL"
  case largestAccessibility = "UICTContentSizeCategoryAccessibilityXXXL"
}

/// The state the app opens in, as `RootView.Fixture` names it.
enum FixtureState: String {
  /// Signed in on the preview Household and Pets, on Today.
  case signedIn
  /// On Sign-in, where signing in fails with invalid credentials.
  case signedOut
  case signInUnavailable
  case noHousehold
  /// Signed in, with the Household loading for good.
  case loadingHousehold
  /// The "Move photo" sheet on its own, on a landscape photo.
  case petPhotoFraming
}

extension XCUIApplication {
  /// The app on the in-memory fixture stores in `state`, with text at `size`.
  static func launchedOnFixtures(
    _ state: FixtureState = .signedIn, at size: TextSize
  ) -> XCUIApplication {
    let app = XCUIApplication()
    // KiwiTrackerApp reads "-KiwiFixtures" and the state after it in DEBUG builds.
    app.launchArguments = [
      "-KiwiFixtures", state.rawValue, "-UIPreferredContentSizeCategoryName", size.rawValue,
    ]
    app.launch()
    return app
  }
}
