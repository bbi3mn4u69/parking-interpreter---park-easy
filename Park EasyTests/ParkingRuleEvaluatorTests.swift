import Foundation
import Testing
@testable import Park_Easy

@MainActor
struct ParkingRuleEvaluatorTests {
    private let calendar = Calendar.gregorianUTC

    @Test func `time limited parking allows a stay within the limit`() throws {
        let arrival = try #require(calendar.date(from: DateComponents(
            year: 2026, month: 8, day: 25, hour: 14, minute: 30
        )))

        let result = ParkingRuleEvaluator.evaluate(
            sign: .oneHourWeekday,
            arrival: arrival,
            durationMinutes: 60,
            calendar: calendar
        )

        #expect(result.decision == .allowed)
        #expect(result.maximumStayMinutes == 60)
        #expect(result.plannedDeparture == calendar.date(byAdding: .minute, value: 60, to: arrival))
        #expect(result.latestPermittedDeparture == calendar.date(byAdding: .minute, value: 60, to: arrival))
    }

    @Test func `time limited parking rejects a stay over the limit`() throws {
        let arrival = try #require(calendar.date(from: DateComponents(
            year: 2026, month: 8, day: 25, hour: 14, minute: 30
        )))

        let result = ParkingRuleEvaluator.evaluate(
            sign: .oneHourWeekday,
            arrival: arrival,
            durationMinutes: 300,
            calendar: calendar
        )

        #expect(result.decision == .notAllowed(reason: .exceedsTimeLimit(maximumMinutes: 60)))
        #expect(result.latestPermittedDeparture == calendar.date(byAdding: .minute, value: 60, to: arrival))
    }

    @Test func `inactive weekday restriction does not limit a weekend stay`() throws {
        let saturday = try #require(calendar.date(from: DateComponents(
            year: 2026, month: 8, day: 29, hour: 14, minute: 30
        )))

        let result = ParkingRuleEvaluator.evaluate(
            sign: .oneHourWeekday,
            arrival: saturday,
            durationMinutes: 300,
            calendar: calendar
        )

        #expect(result.decision == .allowed)
        #expect(result.maximumStayMinutes == nil)
        #expect(result.latestPermittedDeparture == nil)
    }

    @Test(arguments: [
        (ParkingSign.noStoppingSample, ParkingDenialReason.noStopping),
        (ParkingSign.permitZoneSample, ParkingDenialReason.permitRequired),
        (ParkingSign.clearwaySample, ParkingDenialReason.clearway)
    ])
    func `active prohibitive restrictions reject parking`(
        sign: ParkingSign,
        expectedReason: ParkingDenialReason
    ) throws {
        let arrival = try #require(calendar.date(from: DateComponents(
            year: 2026, month: 8, day: 25, hour: 8, minute: 30
        )))

        let result = ParkingRuleEvaluator.evaluate(
            sign: sign,
            arrival: arrival,
            durationMinutes: 15,
            calendar: calendar
        )

        #expect(result.decision == .notAllowed(reason: expectedReason))
    }

    @Test func `overnight time range includes times on both sides of midnight`() {
        let range = TimeRange(start: TimeOfDay(hour: 22), end: TimeOfDay(hour: 6))

        #expect(range.contains(TimeOfDay(hour: 23, minute: 30)))
        #expect(range.contains(TimeOfDay(hour: 5, minute: 59)))
        #expect(!range.contains(TimeOfDay(hour: 12)))
    }
}

private extension Calendar {
    static var gregorianUTC: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }
}
