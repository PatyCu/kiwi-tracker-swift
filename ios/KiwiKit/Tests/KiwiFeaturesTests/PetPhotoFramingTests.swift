import Foundation
import Testing

@testable import KiwiFeatures

@Suite struct PetPhotoFramingTests {
  // Covers: PHOTO-036
  @Test func stepsByTenthsAndStopsAtBothEdges() throws {
    var framing = try PetPhotoFraming(reading: testPhoto(width: 600, height: 1200))

    framing.step(by: 2)
    let stepped = framing.position
    framing.step(by: 10)
    let atBottom = framing.position
    framing.step(by: -20)

    #expect(abs(stepped - 0.7) < 0.0001)
    #expect(atBottom == 1)
    #expect(framing.position == 0)
  }

  // Covers: PHOTO-036
  @Test func keepsASquarePhotoCentred() throws {
    var framing = try PetPhotoFraming(reading: testPhoto(width: 900, height: 900))

    framing.step(by: 3)
    framing.position = 0

    #expect(framing.position == 0.5)
  }
}
