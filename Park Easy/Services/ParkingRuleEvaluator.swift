import Foundation

nonisolated enum ParkingRuleEvaluator {
    static func evaluate(
        sign: ParkingSign,
        arrival: Date,
        durationMinutes: Int,
        calendar: Calendar = .current
    ) -> ParkingEvaluation {
        let plannedDeparture = calendar.date(
            byAdding: .minute,
            value: durationMinutes,
            to: arrival
        ) ?? arrival

        guard sign.activeDays.contains(arrival, calendar: calendar),
              sign.activePeriod.contains(arrival, calendar: calendar) else {
            return ParkingEvaluation(
                decision: .allowed,
                plannedDeparture: plannedDeparture,
                latestPermittedDeparture: nil,
                maximumStayMinutes: nil
            )
        }

        switch sign.parkingType {
        case .timeLimited(let maximumMinutes):
            let latestDeparture = calendar.date(
                byAdding: .minute,
                value: maximumMinutes,
                to: arrival
            ) ?? arrival
            let decision: ParkingDecision = durationMinutes <= maximumMinutes
                ? .allowed
                : .notAllowed(reason: .exceedsTimeLimit(maximumMinutes: maximumMinutes))

            return ParkingEvaluation(
                decision: decision,
                plannedDeparture: plannedDeparture,
                latestPermittedDeparture: latestDeparture,
                maximumStayMinutes: maximumMinutes
            )

        case .permitZone where sign.parkingCondition == .permitRequired:
            return denied(.permitRequired, plannedDeparture: plannedDeparture)
        case .noStopping:
            return denied(.noStopping, plannedDeparture: plannedDeparture)
        case .clearway:
            return denied(.clearway, plannedDeparture: plannedDeparture)
        case .permitZone:
            return ParkingEvaluation(
                decision: .allowed,
                plannedDeparture: plannedDeparture,
                latestPermittedDeparture: nil,
                maximumStayMinutes: nil
            )
        }
    }

    private static func denied(
        _ reason: ParkingDenialReason,
        plannedDeparture: Date
    ) -> ParkingEvaluation {
        ParkingEvaluation(
            decision: .notAllowed(reason: reason),
            plannedDeparture: plannedDeparture,
            latestPermittedDeparture: nil,
            maximumStayMinutes: nil
        )
    }
}
