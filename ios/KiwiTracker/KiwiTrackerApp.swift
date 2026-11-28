import KiwiData
import KiwiFeatures
import SwiftUI

@main
struct KiwiTrackerApp: App {
  private let root: RootView

  init() {
    #if DEBUG
      // The accessibility tests launch with this argument (FixtureLaunch.swift), optionally
      // followed by a `RootView.Fixture`, to run on fixture data, with no backend.
      let arguments = ProcessInfo.processInfo.arguments
      if let flag = arguments.firstIndex(of: "-KiwiFixtures") {
        let state = arguments.dropFirst(flag + 1).first.flatMap(RootView.Fixture.init(rawValue:))
        root = .fixtures(state ?? .signedIn)
        return
      }
    #endif
    do {
      let backend = SupabaseBackend(config: try SupabaseConfig(bundle: .main))
      root = RootView(
        auth: SupabasePasswordAuth(backend: backend),
        households: SupabaseHouseholdStore(backend: backend),
        pets: SupabasePetStore(backend: backend),
        photos: CachedPetPhotoStore(store: SupabasePetPhotoStore(backend: backend))
      )
    } catch {
      // The message names the missing or invalid key, so whoever set up the build can fix it.
      root = RootView(signInUnavailable: error.description)
    }
  }

  var body: some Scene {
    WindowGroup {
      root
    }
  }
}
