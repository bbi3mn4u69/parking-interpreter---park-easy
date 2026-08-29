import Foundation

nonisolated enum ParkingDenialReason: Hashable {
    case exceedsTimeLimit(maximumMinutes: Int)
    case noStopping
    case permitRequired
    case clearway
}

nonisolated enum ParkingDecision: Hashable {
    case allowed
    case notAllowed(reason: ParkingDenialReason)
}

nonisolated struct ParkingEvaluation: Hashable {
    let decision: ParkingDecision
    let plannedDeparture: Date
    let latestPermittedDeparture: Date?
    let maximumStayMinutes: Int?
}
