import Foundation

nonisolated struct ParkingSign: Identifiable, Hashable {
    let id: UUID
    var parkingType: ParkingType
    var activeDays: ActiveDayRule
    var activePeriod: TimeRange
    var parkingCondition: ParkingCondition
    var zoneDirection: ParkingDirection

    init(
        id: UUID = UUID(),
        parkingType: ParkingType,
        activeDays: ActiveDayRule,
        activePeriod: TimeRange,
        parkingCondition: ParkingCondition = .none,
        zoneDirection: ParkingDirection = .notSpecified
    ) {
        self.id = id
        self.parkingType = parkingType
        self.activeDays = activeDays
        self.activePeriod = activePeriod
        self.parkingCondition = parkingCondition
        self.zoneDirection = zoneDirection
    }
}

nonisolated enum ParkingType: Hashable {
    case timeLimited(minutes: Int)
    case permitZone
    case noStopping
    case clearway
}

nonisolated enum ActiveDayRule: String, CaseIterable, Hashable, Codable {
    case weekdays = "Monday–Friday"
    case weekends = "Saturday–Sunday"
    case everyDay = "Every day"

    func contains(_ date: Date, calendar: Calendar) -> Bool {
        switch (self, calendar.component(.weekday, from: date)) {
        case (.everyDay, _), (.weekdays, 2...6), (.weekends, 1), (.weekends, 7):
            true
        default:
            false
        }
    }
}

nonisolated enum ParkingCondition: String, CaseIterable, Hashable, Codable {
    case none = "No permit required"
    case permitRequired = "Permit required"
    case meterPaymentRequired = "Meter payment required"
    case ticketRequired = "Ticket required"
}

nonisolated enum ParkingDirection: String, CaseIterable, Hashable, Codable {
    case leftOfSign = "Left of sign"
    case rightOfSign = "Right of sign"
    case bothDirections = "Both directions"
    case notSpecified = "Not specified"
}

nonisolated struct TimeOfDay: Hashable, Comparable {
    let hour: Int
    let minute: Int

    init(hour: Int, minute: Int = 0) {
        self.hour = hour
        self.minute = minute
    }

    var minutesSinceMidnight: Int {
        hour * 60 + minute
    }

    static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        lhs.minutesSinceMidnight < rhs.minutesSinceMidnight
    }
}

nonisolated struct TimeRange: Hashable {
    var start: TimeOfDay
    var end: TimeOfDay

    static let allDay = TimeRange(start: TimeOfDay(hour: 0), end: TimeOfDay(hour: 0))

    func contains(_ time: TimeOfDay) -> Bool {
        if start == end {
            return true
        }

        if start < end {
            return time >= start && time < end
        }

        return time >= start || time < end
    }

    func contains(_ date: Date, calendar: Calendar) -> Bool {
        contains(TimeOfDay(
            hour: calendar.component(.hour, from: date),
            minute: calendar.component(.minute, from: date)
        ))
    }
}
