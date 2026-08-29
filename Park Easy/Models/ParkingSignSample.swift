import Foundation

nonisolated struct ParkingSignSample: Identifiable, Hashable, Decodable {
    let id: String
    let displayName: String
    let imageName: String
    let sign: ParkingSign

    private enum CodingKeys: String, CodingKey {
        case id
        case displayName
        case imageName
        case parkingType
        case maximumMinutes
        case activeDays
        case startHour
        case startMinute
        case endHour
        case endMinute
        case parkingCondition
        case zoneDirection
    }

    private enum EncodedParkingType: String, Decodable {
        case timeLimited
        case permitZone
        case noStopping
        case clearway
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        displayName = try values.decode(String.self, forKey: .displayName)
        imageName = try values.decode(String.self, forKey: .imageName)

        let encodedType = try values.decode(EncodedParkingType.self, forKey: .parkingType)
        let parkingType: ParkingType
        switch encodedType {
        case .timeLimited:
            parkingType = .timeLimited(
                minutes: try values.decode(Int.self, forKey: .maximumMinutes)
            )
        case .permitZone:
            parkingType = .permitZone
        case .noStopping:
            parkingType = .noStopping
        case .clearway:
            parkingType = .clearway
        }

        let activeDays = try values.decode(ActiveDayRule.self, forKey: .activeDays)
        let activePeriod = TimeRange(
            start: TimeOfDay(
                hour: try values.decode(Int.self, forKey: .startHour),
                minute: try values.decodeIfPresent(Int.self, forKey: .startMinute) ?? 0
            ),
            end: TimeOfDay(
                hour: try values.decode(Int.self, forKey: .endHour),
                minute: try values.decodeIfPresent(Int.self, forKey: .endMinute) ?? 0
            )
        )
        let condition = try values.decode(ParkingCondition.self, forKey: .parkingCondition)
        let direction = try values.decode(ParkingDirection.self, forKey: .zoneDirection)

        sign = ParkingSign(
            parkingType: parkingType,
            activeDays: activeDays,
            activePeriod: activePeriod,
            parkingCondition: condition,
            zoneDirection: direction
        )
    }

    func imageData(bundle: Bundle = .main) -> Data? {
        let nestedURL = bundle.url(
            forResource: imageName,
            withExtension: nil,
            subdirectory: "ParkingSignAssets"
        )
        let rootURL = bundle.url(forResource: imageName, withExtension: nil)
        guard let url = nestedURL ?? rootURL else { return nil }
        return try? Data(contentsOf: url)
    }
}

nonisolated enum ParkingSignSampleCatalog {
    static func load(bundle: Bundle = .main) throws -> [ParkingSignSample] {
        let nestedURL = bundle.url(
            forResource: "ParkingSignSamples",
            withExtension: "json",
            subdirectory: "ParkingSignAssets"
        )
        let rootURL = bundle.url(forResource: "ParkingSignSamples", withExtension: "json")
        guard let url = nestedURL ?? rootURL else {
            throw CatalogError.missingCatalog
        }
        return try decode(Data(contentsOf: url))
    }

    static func decode(_ data: Data) throws -> [ParkingSignSample] {
        try JSONDecoder().decode([ParkingSignSample].self, from: data)
    }

    enum CatalogError: Error {
        case missingCatalog
    }
}
