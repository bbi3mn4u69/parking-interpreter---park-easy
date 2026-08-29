import Foundation
import Testing
@testable import Park_Easy

@MainActor
struct ParkingFlowModelTests {
    @Test func `recognising a sample sign begins the review step`() {
        let model = ParkingFlowModel(now: Date(timeIntervalSince1970: 100))

        model.recogniseSample(imageData: Data([1, 2, 3]))

        #expect(model.selectedSign == .oneHourWeekday)
        #expect(model.capturedImageData == Data([1, 2, 3]))
        #expect(model.path == [.review])
    }

    @Test func `reset clears journey state and uses the supplied current time`() {
        let initialDate = Date(timeIntervalSince1970: 100)
        let resetDate = Date(timeIntervalSince1970: 200)
        let model = ParkingFlowModel(now: initialDate)
        model.recogniseSample(imageData: Data([1]))
        model.durationMinutes = 120
        model.result = ParkingEvaluation(
            decision: .allowed,
            plannedDeparture: resetDate,
            latestPermittedDeparture: nil,
            maximumStayMinutes: nil
        )

        model.reset(now: resetDate)

        #expect(model.path.isEmpty)
        #expect(model.selectedSign == nil)
        #expect(model.capturedImageData == nil)
        #expect(model.arrival == resetDate)
        #expect(model.durationMinutes == 60)
        #expect(model.result == nil)
    }
}
