import Foundation
import ImageIO
import UniformTypeIdentifiers

/// A picked photo being framed: where along its longer side the stored square sits.
nonisolated struct PetPhotoFraming: Identifiable, Sendable {
  /// Which of the photo's sides is longer, so the way it moves; `nil` when it's square.
  enum LongerSide: Sendable {
    case horizontal, vertical
  }

  let id = UUID()
  /// The picked data, prepared from once the Member chooses.
  let original: Data
  /// The photo, oriented and scaled down to a screen's size, to frame it on.
  let thumbnail: Data
  let longerSide: LongerSide?
  /// Where the square sits along the longer side: 0 at the top or left edge, 1 at the bottom or
  /// right edge. Opens centred; a square photo stays there.
  var position = 0.5 {
    didSet { position = longerSide == nil ? 0.5 : min(max(position, 0), 1) }
  }

  /// Reads the photo in `data`, which reading a full-size photo makes slow, so call it off the
  /// main actor.
  init(reading data: Data) throws(PetPhotoPreparationError) {
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceShouldCacheImmediately: true,
      kCGImageSourceThumbnailMaxPixelSize: thumbnailSide,
    ]
    let output = NSMutableData()
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
      let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
      let destination = CGImageDestinationCreateWithData(
        output, UTType.jpeg.identifier as CFString, 1, nil)
    else { throw .unreadable }
    CGImageDestinationAddImage(
      destination, image, [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary)
    guard CGImageDestinationFinalize(destination) else { throw .unreadable }
    original = data
    thumbnail = output as Data
    longerSide =
      image.width == image.height ? nil : image.width > image.height ? .horizontal : .vertical
  }

  /// Moves the square `tenths` tenths of the way along the longer side, stopping at its edges.
  mutating func step(by tenths: Int) {
    position += Double(tenths) / 10
  }
}

/// The longer side of the photo framed on screen: past a 3x screen's width, so its shorter side
/// stays sharp for photos up to 2:1.
nonisolated private let thumbnailSide = 2400
