import Foundation

struct SpoolmanSpool: Codable {
    let id: Int?
    let filament: SpoolmanFilament
    let remainingWeight: Float?
    let usedWeight: Float
    let location: String?
    let lotNr: String?
    let archived: Bool

    enum CodingKeys: String, CodingKey {
        case id, filament, location, archived
        case remainingWeight = "remaining_weight"
        case usedWeight = "used_weight"
        case lotNr = "lot_nr"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(Int.self, forKey: .id)
        filament = try container.decode(SpoolmanFilament.self, forKey: .filament)
        remainingWeight = try container.decodeIfPresent(Float.self, forKey: .remainingWeight)
        usedWeight = try container.decodeIfPresent(Float.self, forKey: .usedWeight) ?? 0
        location = try container.decodeIfPresent(String.self, forKey: .location)
        lotNr = try container.decodeIfPresent(String.self, forKey: .lotNr)
        archived = try container.decodeIfPresent(Bool.self, forKey: .archived) ?? false
    }
}

struct SpoolmanFilament: Codable {
    let id: Int
    let name: String
    let material: String
    let vendor: SpoolmanVendor?
    let colorHex: String?
    let settingsExtruderTemp: Int?
    let settingsBedTemp: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, material, vendor
        case colorHex = "color_hex"
        case settingsExtruderTemp = "settings_extruder_temp"
        case settingsBedTemp = "settings_bed_temp"
    }
}

struct SpoolmanVendor: Codable {
    let name: String
}
