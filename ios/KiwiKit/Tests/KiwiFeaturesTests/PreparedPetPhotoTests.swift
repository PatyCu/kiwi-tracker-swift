import Foundation
import ImageIO
import Testing

@testable import KiwiFeatures

@Suite struct PreparedPetPhotoTests {
  /// A banded photo's shape, and the two points of the stored square sampled along its longer side,
  /// near its top or left edge and near its bottom or right edge.
  enum Shape: CaseIterable {
    case landscape, portrait

    var size: (width: Int, height: Int) { self == .landscape ? (1200, 600) : (600, 1200) }

    func edges(ofSide side: Int) -> [(x: Int, y: Int)] {
      let inset = 8
      return self == .landscape
        ? [(inset, side / 2), (side - inset, side / 2)]
        : [(side / 2, inset), (side / 2, side - inset)]
    }
  }

  // Covers: PHOTO-004
  @Test(
    arguments: Shape.allCases,
    [(0.0, [TestPhotoBand.start, .middle]), (0.5, [.middle, .middle]), (1.0, [.middle, .end])])
  func storesTheSquareWhereTheMemberFramedIt(
    shape: Shape, framed: (position: Double, bands: [TestPhotoBand])
  ) throws {
    let photo = testPhoto(width: shape.size.width, height: shape.size.height, bandedEnds: true)

    let prepared = try preparedPetPhoto(from: photo, at: framed.position)

    let side = try #require(imageProperties(of: prepared)[kCGImagePropertyPixelWidth] as? Int)
    #expect(imageProperties(of: prepared)[kCGImagePropertyPixelHeight] as? Int == side)
    #expect(shape.edges(ofSide: side).map { band(of: prepared, x: $0.x, y: $0.y) } == framed.bands)
  }

  // Covers: PHOTO-008
  @Test func scalesAPhotoDownTo512pxAndStoresItAsJPEG() throws {
    let prepared = try preparedPetPhoto(from: testPhoto(width: 3000, height: 4000), at: 0.3)

    let properties = imageProperties(of: prepared)
    #expect(properties[kCGImagePropertyPixelWidth] as? Int == 512)
    #expect(properties[kCGImagePropertyPixelHeight] as? Int == 512)
    let source = try #require(CGImageSourceCreateWithData(prepared as CFData, nil))
    #expect(CGImageSourceGetType(source) as String? == "public.jpeg")
  }

  // Covers: PHOTO-009
  @Test func keepsASmallPhotoAtItsSize() throws {
    let prepared = try preparedPetPhoto(from: testPhoto(width: 300, height: 200), at: 1)

    let properties = imageProperties(of: prepared)
    #expect(properties[kCGImagePropertyPixelWidth] as? Int == 200)
    #expect(properties[kCGImagePropertyPixelHeight] as? Int == 200)
  }

  // Covers: PHOTO-005
  @Test func reportsAPhotoItCannotRead() {
    #expect(throws: PetPhotoPreparationError.unreadable) {
      try preparedPetPhoto(from: Data("not a photo".utf8), at: 0.5)
    }
  }

  // Covers: PHOTO-010
  @Test func storesAPhotoWithoutItsLocation() throws {
    let original = testPhoto(width: 800, height: 600, location: true)
    #expect(imageProperties(of: original)[kCGImagePropertyGPSDictionary] != nil)

    let prepared = try preparedPetPhoto(from: original, at: 0.5)

    #expect(imageProperties(of: prepared)[kCGImagePropertyGPSDictionary] == nil)
  }
}
