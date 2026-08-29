import Foundation

extension ParkingSign {
    static let oneHourWeekday = ParkingSign(
        parkingType: .timeLimited(minutes: 60),
        activeDays: .weekdays,
        activePeriod: TimeRange(
            start: TimeOfDay(hour: 8),
            end: TimeOfDay(hour: 18)
        )
    )

    static let twoHourEveryDay = ParkingSign(
        parkingType: .timeLimited(minutes: 120),
        activeDays: .everyDay,
        activePeriod: TimeRange(
            start: TimeOfDay(hour: 9),
            end: TimeOfDay(hour: 17)
        )
    )

    static let permitZoneSample = ParkingSign(
        parkingType: .permitZone,
        activeDays: .everyDay,
        activePeriod: .allDay,
        parkingCondition: .permitRequired
    )

    static let noStoppingSample = ParkingSign(
        parkingType: .noStopping,
        activeDays: .everyDay,
        activePeriod: .allDay
    )

    static let clearwaySample = ParkingSign(
        parkingType: .clearway,
        activeDays: .weekdays,
        activePeriod: TimeRange(
            start: TimeOfDay(hour: 7),
            end: TimeOfDay(hour: 9)
        )
    )
}
