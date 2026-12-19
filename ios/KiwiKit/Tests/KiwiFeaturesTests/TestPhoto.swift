import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// A JPEG `width` by `height` pixels, as a photo from the library would be, optionally with
/// location metadata. With `bandedEnds`, the first and last sixth of its longer side are black
/// (top or left) and white (bottom or right), around a grey middle.
nonisolated func testPhoto(
  width: Int, height: Int, location: Bool = false, bandedEnds: Bool = false
) -> Data {
  let context = CGContext(
    data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
  context?.setFillColor(CGColor(gray: 0.5, alpha: 1))
  context?.fill(CGRect(x: 0, y: 0, width: width, height: height))
  if bandedEnds {
    // The context's origin is at the bottom left, so the top band is drawn at the highest y.
    let band = max(width, height) / 6
    let (top, bottom) =
      width >= height
      ? (
        CGRect(x: 0, y: 0, width: band, height: height),
        CGRect(x: width - band, y: 0, width: band, height: height)
      )
      : (
        CGRect(x: 0, y: height - band, width: width, height: band),
        CGRect(x: 0, y: 0, width: width, height: band)
      )
    context?.setFillColor(CGColor(gray: 0, alpha: 1))
    context?.fill(top)
    context?.setFillColor(CGColor(gray: 1, alpha: 1))
    context?.fill(bottom)
  }
  let output = NSMutableData()
  guard let image = context?.makeImage(),
    let destination = CGImageDestinationCreateWithData(
      output, UTType.jpeg.identifier as CFString, 1, nil)
  else { return Data() }
  var properties: [CFString: Any] = [:]
  if location {
    properties[kCGImagePropertyGPSDictionary] = [
      kCGImagePropertyGPSLatitude: 40.4168, kCGImagePropertyGPSLatitudeRef: "N",
      kCGImagePropertyGPSLongitude: 3.7038, kCGImagePropertyGPSLongitudeRef: "W",
    ]
  }
  CGImageDestinationAddImage(destination, image, properties as CFDictionary)
  CGImageDestinationFinalize(destination)
  return output as Data
}

/// The pixel size and properties of the image in `data`.
nonisolated func imageProperties(of data: Data) -> [CFString: Any] {
  guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return [:] }
  return CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] ?? [:]
}

/// The part of a `bandedEnds` test photo a pixel shows: its top or left end, its middle, or its
/// bottom or right end.
nonisolated enum TestPhotoBand: Equatable {
  case start, middle, end
}

/// Which part of a `bandedEnds` test photo the pixel at `x`, `y`, from the top left, of the image
/// in `data` shows.
nonisolated func band(of data: Data, x: Int, y: Int) -> TestPhotoBand? {
  guard let source = CGImageSourceCreateWithData(data as CFData, nil),
    let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
  else { return nil }
  var pixel = [UInt8](repeating: 0, count: 4)
  let drawn = pixel.withUnsafeMutableBytes { buffer -> Bool in
    guard
      let context = CGContext(
        data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { return false }
    // Draws the image so that its pixel at x, y lands on the context's only pixel.
    context.draw(
      image,
      in: CGRect(
        x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
    return true
  }
  guard drawn else { return nil }
  switch pixel[0] {
  case ..<64: return .start
  case 192...: return .end
  default: return .middle
  }
}
