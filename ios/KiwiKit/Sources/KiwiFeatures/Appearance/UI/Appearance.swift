import SwiftUI

/// How the app looks: following the device, or always light or dark. Kept on this device by
/// `RootView`, so a launch starts with the last choice, and the first one at System. The raw
/// values are what's stored: renaming one sends that choice back to System.
enum Appearance: String, CaseIterable, Hashable {
  case system, light, dark

  var label: LocalizedStringKey {
    switch self {
    case .system: "System"
    case .light: "Light"
    case .dark: "Dark"
    }
  }

  var systemImage: String {
    switch self {
    case .system: "circle.lefthalf.filled"
    case .light: "sun.max"
    case .dark: "moon"
    }
  }

  /// System is `nil`, so the app follows the device.
  var colorScheme: ColorScheme? {
    switch self {
    case .system: nil
    case .light: .light
    case .dark: .dark
    }
  }
}

extension EnvironmentValues {
  /// The app's appearance, set by `RootView` everywhere below it.
  @Entry var appearance: Binding<Appearance> = .constant(.system)
}
