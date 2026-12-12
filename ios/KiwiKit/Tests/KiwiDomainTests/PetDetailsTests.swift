import Foundation
import KiwiDomain
import Testing

@Suite struct PetDetailsTests {
  // Covers: PET-020, PET-021
  @Test func trimsTheNameAndBreedAndSavesAnEmptyBreedAsNone() {
    #expect(
      PetDetails(name: " Murri ", species: .cat, breed: "  ").normalized()
        == PetDetails(name: "Murri", species: .cat))
    #expect(
      PetDetails(name: "Kiwi", species: .cat, breed: " Tabby ").normalized().breed == "Tabby")
  }

  // Covers: PET-019
  @Test(arguments: ["", "   "])
  func needsAName(name: String) {
    #expect(!PetDetails(name: name, species: .cat).isValid(now: today, calendar: madrid))
  }

  // Covers: PET-022, PET-023
  @Test func acceptsNoDateOfBirthOrOneUpToToday() {

    #expect(details(nil).isValid(now: today, calendar: madrid))
    #expect(
      details(BirthDate(year: 2026, month: 11, day: 22)).isValid(now: today, calendar: madrid))
    #expect(
      !details(BirthDate(year: 2026, month: 11, day: 23)).isValid(now: today, calendar: madrid))
  }

  // Covers: PET-050
  @Test func acceptsTodayFromLocalMidnightUntilItEndsAndNeverTomorrow() {
    // 00:10 on 23 November in Tokyo, still the 22nd in UTC.
    let justAfterMidnightInTokyo = Date(timeIntervalSince1970: 1_795_360_200)
    // 23:50 on 22 November in Los Angeles, already the 23rd in UTC.
    let lateEveningInLosAngeles = Date(timeIntervalSince1970: 1_795_420_200)

    #expect(
      details(BirthDate(year: 2026, month: 11, day: 23))
        .isValid(now: justAfterMidnightInTokyo, calendar: tokyo))
    #expect(
      !details(BirthDate(year: 2026, month: 11, day: 24))
        .isValid(now: justAfterMidnightInTokyo, calendar: tokyo))
    #expect(
      details(BirthDate(year: 2026, month: 11, day: 22))
        .isValid(now: lateEveningInLosAngeles, calendar: losAngeles))
    #expect(
      !details(BirthDate(year: 2026, month: 11, day: 23))
        .isValid(now: lateEveningInLosAngeles, calendar: losAngeles))
  }

  // Covers: PET-024
  @Test func keepsTheDayChosenWhateverTheTimeZone() {
    // 23:30 on 22 November in Madrid is already the 23rd in Tokyo.
    let lateEvening = Date(timeIntervalSince1970: 1_795_386_600)
    let chosen = BirthDate(lateEvening, in: madrid)

    #expect(chosen == BirthDate(year: 2026, month: 11, day: 22))
    #expect(BirthDate(lateEvening, in: tokyo) == BirthDate(year: 2026, month: 11, day: 23))
    #expect(BirthDate(chosen.date(in: tokyo), in: tokyo) == chosen)
  }
}

/// Miso's details, born on `day`.
private func details(_ day: BirthDate?) -> PetDetails {
  PetDetails(name: "Miso", species: .cat, birthDate: day)
}

private let madrid = calendar("Europe/Madrid")
private let tokyo = calendar("Asia/Tokyo")
private let losAngeles = calendar("America/Los_Angeles")
/// Noon on 22 November 2026 in Madrid.
private let today = Date(timeIntervalSince1970: 1_795_345_200)

private func calendar(_ timeZone: String) -> Calendar {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = TimeZone(identifier: timeZone) ?? .gmt
  return calendar
}
