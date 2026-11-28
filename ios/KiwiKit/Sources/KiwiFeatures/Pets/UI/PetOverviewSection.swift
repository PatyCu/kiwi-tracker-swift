import KiwiDesign
import KiwiDomain
import SwiftUI

/// The selected Pet's overview on the Pets tab: the Overview section, the Up next section, then the
/// Pet's activity. Each part is a placeholder until its feature replaces it.
struct PetOverviewSection: View {
  let pet: Pet

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      VStack(alignment: .leading, spacing: 12) {
        SectionHeader("Overview", compact: true)
        status
      }
      SectionHeader("Up next")
      upNext
      activity
        .padding(.top, 28)
        // The accessibility tests find the activity by this identifier, since it has no heading.
        .accessibilityIdentifier("PetOverview.activity")
    }
  }

  // The Pet status feature (#39) replaces this.
  private var status: some View {
    PlaceholderCard(
      title: "Pet status",
      description: "This arrives in a later migration phase.",
      systemImage: "heart.text.square"
    )
  }

  // Upcoming care (#47) replaces this.
  private var upNext: some View {
    PlaceholderCard(
      title: "Upcoming care",
      description: "This arrives in a later migration phase."
    )
  }

  // The Per-pet timeline (#33) replaces this.
  private var activity: some View {
    PlaceholderCard(
      title: "Logging and recent timeline",
      description: "This arrives in a later migration phase.",
      systemImage: "list.bullet"
    )
  }
}
