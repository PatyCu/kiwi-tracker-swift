import SwiftUI

/// A `Form` section's title, in `Palette.muted`: the system's secondary color doesn't reach
/// enough contrast on `Palette.bg`.
public struct FormSectionHeader: View {
  private let title: LocalizedStringKey

  public init(_ title: LocalizedStringKey) {
    self.title = title
  }

  public var body: some View {
    Text(title).foregroundStyle(Palette.muted)
  }
}
