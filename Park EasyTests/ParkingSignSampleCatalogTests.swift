import Foundation
import Testing
import UIKit
@testable import Park_Easy

@MainActor
struct ParkingSignSampleCatalogTests {
    @Test func `bundled catalog decodes every supplied parking sign and image`() throws {
        let samples = try ParkingSignSampleCatalog.load()

        #expect(samples.map(\.id) == [
            "two-hour-meter-weekday",
            "four-hour-ticket-weekend",
            "no-stopping-weekday-evening",
            "no-stopping-all-day"
        ])
        #expect(samples.count == 4)

        for sample in samples {
            let imageData = try #require(sample.imageData())
            #expect(UIImage(data: imageData) != nil)
        }
    }

    @Test func `catalog preserves the parsed rules printed on each sign`() throws {
        let samples = try ParkingSignSampleCatalog.load()
        let meter = try #require(samples.first { $0.id == "two-hour-meter-weekday" })
        let ticket = try #require(samples.first { $0.id == "four-hour-ticket-weekend" })
        let eveningNoStopping = try #require(samples.first { $0.id == "no-stopping-weekday-evening" })
        let allDayNoStopping = try #require(samples.first { $0.id == "no-stopping-all-day" })

        #expect(meter.sign.parkingType == .timeLimited(minutes: 120))
        #expect(meter.sign.activeDays == .weekdays)
        #expect(meter.sign.activePeriod == TimeRange(
            start: TimeOfDay(hour: 7),
            end: TimeOfDay(hour: 22)
        ))
        #expect(meter.sign.parkingCondition == .meterPaymentRequired)
        #expect(meter.sign.zoneDirection == .leftOfSign)

        #expect(ticket.sign.parkingType == .timeLimited(minutes: 240))
        #expect(ticket.sign.activeDays == .weekends)
        #expect(ticket.sign.activePeriod == TimeRange(
            start: TimeOfDay(hour: 7),
            end: TimeOfDay(hour: 22)
        ))
        #expect(ticket.sign.parkingCondition == .ticketRequired)
        #expect(ticket.sign.zoneDirection == .leftOfSign)

        #expect(eveningNoStopping.sign.parkingType == .noStopping)
        #expect(eveningNoStopping.sign.activeDays == .weekdays)
        #expect(eveningNoStopping.sign.activePeriod == TimeRange(
            start: TimeOfDay(hour: 16),
            end: TimeOfDay(hour: 19)
        ))
        #expect(eveningNoStopping.sign.zoneDirection == .rightOfSign)

        #expect(allDayNoStopping.sign.parkingType == .noStopping)
        #expect(allDayNoStopping.sign.activeDays == .everyDay)
        #expect(allDayNoStopping.sign.activePeriod == .allDay)
        #expect(allDayNoStopping.sign.zoneDirection == .leftOfSign)
    }

    @Test func `selecting a bundled sample carries its rule and photo into review`() throws {
        let sample = try #require(ParkingSignSampleCatalog.load().first)
        let imageData = try #require(sample.imageData())
        let model = ParkingFlowModel(now: Date(timeIntervalSince1970: 100))

        model.recognise(sample: sample, imageData: imageData)

        #expect(model.selectedSign == sample.sign)
        #expect(model.capturedImageData == imageData)
        #expect(model.path == [.review])
    }
}
