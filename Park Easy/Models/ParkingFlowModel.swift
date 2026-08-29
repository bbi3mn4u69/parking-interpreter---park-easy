import Foundation
import Observation

enum ParkingRoute: Hashable {
    case review
    case arrival
    case duration
    case result
}

@Observable
final class ParkingFlowModel {
    var path: [ParkingRoute] = []
    var selectedSign: ParkingSign?
    var capturedImageData: Data?
    var arrival: Date
    var durationMinutes = 60
    var result: ParkingEvaluation?

    init(now: Date = .now) {
        arrival = now
    }

    func recogniseSample(imageData: Data?) {
        capturedImageData = imageData
        selectedSign = .oneHourWeekday
        path = [.review]
    }

    func recognise(sample: ParkingSignSample, imageData: Data) {
        capturedImageData = imageData
        selectedSign = sample.sign
        path = [.review]
    }

    @discardableResult
    func recogniseImage(imageData: Data?) -> Bool {
        guard let imageData, !imageData.isEmpty else { return false }
        recogniseSample(imageData: imageData)
        return true
    }

    func evaluate(calendar: Calendar = .current) {
        guard let selectedSign else { return }
        result = ParkingRuleEvaluator.evaluate(
            sign: selectedSign,
            arrival: arrival,
            durationMinutes: durationMinutes,
            calendar: calendar
        )
    }

    func continueToArrival() {
        path.append(.arrival)
    }

    func continueToDuration() {
        path.append(.duration)
    }

    func checkParking(calendar: Calendar = .current) {
        guard selectedSign != nil else { return }
        evaluate(calendar: calendar)
        path.append(.result)
    }

    func reset(now: Date = .now) {
        path.removeAll()
        selectedSign = nil
        capturedImageData = nil
        arrival = now
        durationMinutes = 60
        result = nil
    }
}
