import KiwiDesign
import KiwiDomain
import SwiftUI

/// The app's root: sign-in until someone is signed in, then their Household, then the tabs. Shows
/// why sign-in is unavailable when the app can't set it up. Holds the appearance above all of it,
/// so the choice covers every screen and lasts through sign-out; it's kept on this device across
/// launches.
public struct RootView: View {
  private enum Setup {
    case ready(any PasswordAuth, any HouseholdStore, any PetStore, any PetPhotoStore)
    case unavailable(String)
    #if DEBUG
      /// The framing sheet on its own, for the accessibility audit.
      case petPhotoFraming
    #endif
  }

  private let setup: Setup
  @AppStorage private var appearance: Appearance

  public init(
    auth: any PasswordAuth, households: any HouseholdStore, pets: any PetStore,
    photos: any PetPhotoStore
  ) {
    self.init(.ready(auth, households, pets, photos), appearanceStore: .standard)
  }

  /// For a build that can't offer sign-in; `message` says why.
  public init(signInUnavailable message: String) {
    self.init(.unavailable(message), appearanceStore: .standard)
  }

  private init(_ setup: Setup, appearanceStore: UserDefaults) {
    self.setup = setup
    _appearance = AppStorage(wrappedValue: .system, "kiwi.appearance", store: appearanceStore)
  }

  public var body: some View {
    Group {
      switch setup {
      case .ready(let auth, let households, let pets, let photos):
        SessionView(auth: auth, households: households, pets: pets, photos: photos)
      case .unavailable(let message): SignInUnavailableScreen(message: message)
      #if DEBUG
        case .petPhotoFraming: PetPhotoFramingFixtureView()
      #endif
      }
    }
    .environment(\.appearance, $appearance)
    .preferredColorScheme(appearance.colorScheme)
  }
}

/// Switches on who is signed in.
private struct SessionView: View {
  let auth: any PasswordAuth
  let households: any HouseholdStore
  let pets: any PetStore
  let photos: any PetPhotoStore
  @State private var session: SessionModel

  init(
    auth: any PasswordAuth, households: any HouseholdStore, pets: any PetStore,
    photos: any PetPhotoStore
  ) {
    self.auth = auth
    self.households = households
    self.pets = pets
    self.photos = photos
    _session = State(initialValue: SessionModel(auth: auth))
  }

  var body: some View {
    Group {
      switch session.state {
      case .loading:
        // Reading the stored session takes a moment; a blank screen avoids flashing sign-in.
        Palette.bg.ignoresSafeArea()
      case .signedOut:
        SignInScreen(auth: auth)
      case .signedIn(let user):
        // A new Household, Pets and shell for each sign-in: a new Account never sees the
        // previous Household or its Pets, and every tab starts fresh on Today.
        HouseholdView(households: households, pets: pets, photos: photos, user: user)
          .id(user.id)
      }
    }
    .environment(session)
    .task { await session.observe() }
  }
}

/// Waits for the signed-in Account's Household: loading, then the tabs, an error with Retry, or
/// the no-household screen. Saving pets and the screen titles need the Household. The Pets load
/// alongside it, once per sign-in, and the Pets tab waits for them.
private struct HouseholdView: View {
  let email: String
  @State private var household: HouseholdModel
  /// Loaded by Settings, not here, so a failure never keeps the tabs closed.
  @State private var members: MembersModel
  @State private var pets: PetsModel

  init(
    households: any HouseholdStore, pets: any PetStore, photos: any PetPhotoStore,
    user: SignedInUser
  ) {
    email = user.email
    _household = State(initialValue: HouseholdModel(store: households))
    _members = State(
      initialValue: MembersModel(store: households, signedInAccountID: user.id))
    _pets = State(initialValue: PetsModel(store: pets, photos: photos))
  }

  var body: some View {
    Group {
      switch household.state {
      case .loading:
        LoadingView().centeredOnBackground()
      case .failed:
        // Features that load alongside the Household add their reload to this Retry, so one
        // Retry is enough to open the app.
        LoadErrorView(onRetry: reload).centeredOnBackground()
      case .missing:
        NoHouseholdScreen(email: email, onCheckAgain: reload) { SignOutButton() }
      case .ready(let loaded):
        MainTabView(household: loaded, members: members, pets: pets)
      }
    }
    .task { await household.load() }
    .task { await pets.load() }
  }

  /// Retry and "Check again" reload the Pets too: they likely failed with the Household, and an
  /// Account just added to a Household has its Pets now.
  private func reload() {
    Task { await household.load() }
    Task { await pets.load() }
  }
}

extension View {
  fileprivate func centeredOnBackground() -> some View {
    padding(24)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Palette.bg)
  }
}

#if DEBUG
  extension RootView {
    /// A state the app can open in on fixture data, with no backend.
    public enum Fixture: String, Sendable {
      /// Signed in as the preview Member, with the preview Household and Pets.
      case signedIn
      /// On sign-in, where signing in fails with invalid credentials.
      case signedOut
      case signInUnavailable
      case noHousehold
      /// Signed in, waiting for a Household that never loads.
      case loadingHousehold
      /// The "Move photo" sheet on a landscape photo, on its own.
      case petPhotoFraming
    }

    /// The app's root in `fixture`, for previews and the accessibility tests.
    public static func fixtures(_ fixture: Fixture = .signedIn) -> RootView {
      switch fixture {
      case .signedIn: signedIn(.loads(.preview))
      case .signedOut:
        onFixtures(
          .ready(
            PreviewPasswordAuth(outcome: .fails(.invalidCredentials)),
            PreviewHouseholdStore(), PreviewPetStore(), PreviewPetPhotoStore()))
      case .signInUnavailable: onFixtures(.unavailable(PreviewPasswordAuth.setupError))
      case .noHousehold: signedIn(.missing)
      case .loadingHousehold: signedIn(.staysLoading)
      case .petPhotoFraming: onFixtures(.petPhotoFraming)
      }
    }

    fileprivate static func signedIn(_ outcome: PreviewHouseholdStore.Outcome) -> RootView {
      onFixtures(
        .ready(
          PreviewPasswordAuth(user: .preview), PreviewHouseholdStore(outcome: outcome),
          PreviewPetStore(), PreviewPetPhotoStore()))
    }

    /// Every fixture launch starts at System and leaves the device's own Appearance choice alone.
    private static func onFixtures(_ setup: Setup) -> RootView {
      let suite = "kiwi.fixtures"
      let store = UserDefaults(suiteName: suite) ?? .standard
      store.removePersistentDomain(forName: suite)
      return RootView(setup, appearanceStore: store)
    }
  }

  #Preview("Signed out") {
    RootView.fixtures(.signedOut)
  }

  #Preview("Signed in") {
    RootView.fixtures()
  }

  #Preview("Loading the household") {
    RootView.fixtures(.loadingHousehold)
  }

  #Preview("Household error") {
    RootView.signedIn(.fails)
  }

  #Preview("No household") {
    RootView.fixtures(.noHousehold)
  }

  #Preview("Sign-in unavailable") {
    RootView.fixtures(.signInUnavailable)
  }
#endif
