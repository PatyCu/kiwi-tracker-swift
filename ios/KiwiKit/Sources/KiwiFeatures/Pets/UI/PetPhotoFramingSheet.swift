import KiwiDesign
import SwiftUI

/// "Move photo": the picked photo under a rounded-square hole shaped like the Pet tile, as wide as
/// its shorter side, with the tile's live preview at 92pt. The Member drags the photo along its
/// longer side, without zooming; with VoiceOver, it's adjustable in tenths. Cancel, or swiping
/// down, keeps what the details sheet showed; Choose keeps the photo framed there, with a spinner
/// while it's prepared.
struct PetPhotoFramingSheet: View {
  @Binding var framing: PetPhotoFraming
  let isPreparing: Bool
  let onCancel: () -> Void
  let onChoose: () -> Void

  var body: some View {
    NavigationStack {
      PetPhotoFramingImage(framing: $framing)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Palette.bg)
        .navigationTitle("Move photo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button("Cancel", action: onCancel)
              .disabled(isPreparing)
          }
          ToolbarItem(placement: .confirmationAction) {
            if isPreparing {
              ProgressView()
            } else {
              Button("Choose", action: onChoose)
            }
          }
        }
    }
    .tint(Palette.kiwiText)
    .interactiveDismissDisabled(isPreparing)
  }
}

/// The photo being framed, dimmed outside the hole, above the tile's 92pt preview.
private struct PetPhotoFramingImage: View {
  @Binding var framing: PetPhotoFraming
  /// The position when the drag began; `nil` between drags.
  @State private var dragStart: Double?
  /// The thumbnail, decoded once rather than on every drag.
  @State private var image: UIImage?

  var body: some View {
    Group {
      if let image {
        framer(image)
      } else {
        Palette.bg
      }
    }
    .task(id: framing.id) { image = UIImage(data: framing.thumbnail) }
  }

  private func framer(_ image: UIImage) -> some View {
    VStack(spacing: 24) {
      GeometryReader { geometry in
        let side = min(geometry.size.width, geometry.size.height)
        PetPhotoSquareImage(image: image, framing: framing, side: side)
          .overlay {
            // The dimmed photo around the hole, without covering the hole itself.
            Rectangle()
              .fill(Palette.bg.opacity(0.7))
              .frame(width: geometry.size.width * 3, height: geometry.size.height * 3)
              .mask {
                Rectangle()
                  .overlay {
                    tile(side: side).frame(width: side, height: side).blendMode(.destinationOut)
                  }
                  .compositingGroup()
              }
              .allowsHitTesting(false)
          }
          .frame(width: geometry.size.width, height: geometry.size.height)
          .contentShape(.rect)
          .gesture(drag(side: side, image: image))
          .accessibilityElement()
          .accessibilityLabel("Photo")
          .accessibilityValue(placement)
          .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: framing.step(by: 1)
            case .decrement: framing.step(by: -1)
            @unknown default: break
            }
          }
      }
      .clipped()
      PetPhotoSquareImage(image: image, framing: framing, side: 92)
        .clipShape(tile(side: 92))
        .accessibilityHidden(true)
    }
  }

  /// The Pet tile's rounded square at `side`, its corners scaled from the 92pt tile's.
  private func tile(side: CGFloat) -> RoundedRectangle {
    RoundedRectangle(cornerRadius: side * 28 / 92)
  }

  /// Moves the square under the finger along the longer side: dragging the photo right or down
  /// shows more of its left or top.
  private func drag(side: CGFloat, image: UIImage) -> some Gesture {
    DragGesture(minimumDistance: 0)
      .onChanged { value in
        guard let longerSide = framing.longerSide else { return }
        let start = dragStart ?? framing.position
        dragStart = start
        let room = PetPhotoSquareImage.longerLength(of: image, side: side) - side
        guard room > 0 else { return }
        let moved =
          longerSide == .horizontal ? value.translation.width : value.translation.height
        framing.position = start - moved / room
      }
      .onEnded { _ in dragStart = nil }
  }

  /// Where the square is, as VoiceOver reads it.
  private var placement: String {
    let percent = Int((framing.position * 100).rounded())
    switch (framing.longerSide, percent) {
    case (nil, _), (_, 50): return "Centred"
    case (.vertical, 0): return "At the top"
    case (.vertical, 100): return "At the bottom"
    case (.horizontal, 0): return "At the left"
    case (.horizontal, 100): return "At the right"
    case (.vertical, _): return "\(percent)% from the top"
    case (.horizontal, _): return "\(percent)% from the left"
    }
  }
}

/// The photo scaled so its shorter side is `side`, centred on the square framed at the framing's
/// position, unclipped, in a `side` by `side` frame.
private struct PetPhotoSquareImage: View {
  let image: UIImage
  let framing: PetPhotoFraming
  let side: CGFloat

  /// The photo's longer side when its shorter one is `side`.
  static func longerLength(of image: UIImage, side: CGFloat) -> CGFloat {
    let size = image.size
    return side * max(size.width, size.height) / max(min(size.width, size.height), 1)
  }

  var body: some View {
    let longer = Self.longerLength(of: image, side: side)
    let shift = (0.5 - framing.position) * (longer - side)
    let isHorizontal = framing.longerSide == .horizontal
    Image(uiImage: image)
      .resizable()
      .frame(
        width: isHorizontal ? longer : side,
        height: framing.longerSide == .vertical ? longer : side
      )
      .offset(x: isHorizontal ? shift : 0, y: isHorizontal ? 0 : shift)
      .frame(width: side, height: side)
  }
}

#if DEBUG
  /// The framing sheet on its own, on a landscape fixture photo, for the accessibility audit;
  /// Choose and Cancel just close it.
  struct PetPhotoFramingFixtureView: View {
    @State private var framing = try? PetPhotoFraming(reading: previewLandscapePhoto())
    /// Shows Choose's spinner, as while the chosen photo is prepared.
    var isPreparing = false

    var body: some View {
      Palette.bg
        .ignoresSafeArea()
        .sheet(
          isPresented: Binding(
            get: { framing != nil }, set: { if !$0 { framing = nil } })
        ) {
          if let shown = framing {
            PetPhotoFramingSheet(
              framing: Binding(get: { framing ?? shown }, set: { framing = $0 }),
              isPreparing: isPreparing, onCancel: { framing = nil }, onChoose: { framing = nil })
          }
        }
    }
  }

  #Preview("Landscape") {
    PetPhotoFramingFixtureView()
  }

  #Preview("Preparing") {
    PetPhotoFramingFixtureView(isPreparing: true)
  }

  #Preview("Landscape, dark") {
    PetPhotoFramingFixtureView().preferredColorScheme(.dark)
  }
#endif
