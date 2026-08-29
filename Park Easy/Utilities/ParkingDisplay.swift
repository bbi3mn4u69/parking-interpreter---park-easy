import Foundation

nonisolated enum ParkingDisplay {
    static func duration(_ totalMinutes: Int) -> String {
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        switch (hours, minutes) {
        case (0, let minutes):
            return "\(minutes) \(minutes == 1 ? "minute" : "minutes")"
        case (let hours, 0):
            return "\(hours) \(hours == 1 ? "hour" : "hours")"
        default:
            return "\(hours) \(hours == 1 ? "hour" : "hours") \(minutes) minutes"
        }
    }
}

extension ParkingType {
    var compactLabel: String {
        switch self {
        case .timeLimited(let minutes) where minutes.isMultiple(of: 60):
            return "\(minutes / 60)P"
        case .timeLimited(let minutes):
            return "\(minutes) min"
        case .permitZone:
            return "Permit Zone"
        case .noStopping:
            return "No Stopping"
        case .clearway:
            return "Clearway"
        }
    }

    var reviewLabel: String {
        switch self {
        case .timeLimited(let minutes):
            return "\(compactLabel) · \(ParkingDisplay.duration(minutes)) maximum"
        case .permitZone, .noStopping, .clearway:
            return compactLabel
        }
    }
}

extension TimeOfDay {
    var displayLabel: String {
        let period = hour < 12 ? "AM" : "PM"
        let displayHour = hour % 12 == 0 ? 12 : hour % 12
        return String(format: "%d:%02d %@", displayHour, minute, period)
    }
}

extension TimeRange {
    var displayLabel: String {
        start == end ? "All day" : "\(start.displayLabel) – \(end.displayLabel)"
    }
}

nonisolated struct ParkingResultPresentation: Equatable {
    let isAllowed: Bool
    let kicker: String
    let title: String
    let supportingText: String
    let instructionPrefix: String
    let deadline: Date?
    let fallbackInstruction: String

    init(evaluation: ParkingEvaluation) {
        switch evaluation.decision {
        case .allowed:
            isAllowed = true
            kicker = "Parking allowed"
            title = "You can park here"
            supportingText = evaluation.maximumStayMinutes.map {
                "Maximum stay: \(ParkingDisplay.duration($0))"
            } ?? "The recognised restriction is not active at this time."
            instructionPrefix = "Leave by"
            deadline = evaluation.plannedDeparture
            fallbackInstruction = "Follow the selected parking duration."

        case .notAllowed(let reason):
            isAllowed = false
            kicker = "Parking not allowed"
            title = "You cannot park here"
            deadline = evaluation.latestPermittedDeparture

            switch reason {
            case .exceedsTimeLimit(let maximumMinutes):
                supportingText = "Your planned stay exceeds the \(Self.hyphenatedDuration(maximumMinutes)) limit."
                instructionPrefix = "Allowed until"
                fallbackInstruction = "Shorten your planned stay."
            case .noStopping:
                supportingText = "No Stopping is active at the selected time."
                instructionPrefix = "Restriction active"
                fallbackInstruction = "Do not stop here."
            case .permitRequired:
                supportingText = "A parking permit is required at the selected time."
                instructionPrefix = "Permit required"
                fallbackInstruction = "Do not park without a valid permit."
            case .clearway:
                supportingText = "Clearway restrictions are active at the selected time."
                instructionPrefix = "Clearway active"
                fallbackInstruction = "Do not park here."
            }
        }
    }

    private static func hyphenatedDuration(_ minutes: Int) -> String {
        if minutes.isMultiple(of: 60) {
            let hours = minutes / 60
            return "\(hours)-\(hours == 1 ? "hour" : "hours")"
        }
        return "\(minutes)-minute"
    }
}
