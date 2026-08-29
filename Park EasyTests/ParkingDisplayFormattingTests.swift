import Foundation
import Testing
@testable import Park_Easy

struct ParkingDisplayFormattingTests {
    @Test func `parking type produces review and compact result labels`() {
        #expect(ParkingType.timeLimited(minutes: 60).reviewLabel == "1P · 1 hour maximum")
        #expect(ParkingType.timeLimited(minutes: 120).compactLabel == "2P")
        #expect(ParkingType.noStopping.reviewLabel == "No Stopping")
    }

    @Test func `active period uses the approved readable time range`() {
        let range = TimeRange(
            start: TimeOfDay(hour: 8),
            end: TimeOfDay(hour: 18)
        )

        #expect(range.displayLabel == "8:00 AM – 6:00 PM")
        #expect(TimeRange.allDay.displayLabel == "All day")
    }

    @Test func `duration labels use minutes and hours naturally`() {
        #expect(ParkingDisplay.duration(15) == "15 minutes")
        #expect(ParkingDisplay.duration(60) == "1 hour")
        #expect(ParkingDisplay.duration(150) == "2 hours 30 minutes")
    }

    @Test func `allowed presentation includes explicit outcome and leave instruction`() {
        let departure = Date(timeIntervalSince1970: 3_600)
        let presentation = ParkingResultPresentation(evaluation: ParkingEvaluation(
            decision: .allowed,
            plannedDeparture: departure,
            latestPermittedDeparture: departure,
            maximumStayMinutes: 60
        ))

        #expect(presentation.isAllowed)
        #expect(presentation.kicker == "Parking allowed")
        #expect(presentation.title == "You can park here")
        #expect(presentation.supportingText == "Maximum stay: 1 hour")
        #expect(presentation.instructionPrefix == "Leave by")
        #expect(presentation.deadline == departure)
    }

    @Test func `over limit presentation explains failure without relying on colour`() {
        let deadline = Date(timeIntervalSince1970: 3_600)
        let presentation = ParkingResultPresentation(evaluation: ParkingEvaluation(
            decision: .notAllowed(reason: .exceedsTimeLimit(maximumMinutes: 60)),
            plannedDeparture: Date(timeIntervalSince1970: 18_000),
            latestPermittedDeparture: deadline,
            maximumStayMinutes: 60
        ))

        #expect(!presentation.isAllowed)
        #expect(presentation.kicker == "Parking not allowed")
        #expect(presentation.title == "You cannot park here")
        #expect(presentation.supportingText == "Your planned stay exceeds the 1-hour limit.")
        #expect(presentation.instructionPrefix == "Allowed until")
        #expect(presentation.deadline == deadline)
    }
}
