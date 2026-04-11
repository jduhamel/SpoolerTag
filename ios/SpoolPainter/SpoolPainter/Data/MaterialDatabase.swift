import Foundation

struct MaterialDatabase {
    static let materials: [Material] = [
        Material(name: "PLA", defaultMinTemp: 190, defaultMaxTemp: 220, defaultBedMinTemp: 40, defaultBedMaxTemp: 65),
        Material(name: "ABS", defaultMinTemp: 220, defaultMaxTemp: 260, defaultBedMinTemp: 80, defaultBedMaxTemp: 110),
        Material(name: "PETG", defaultMinTemp: 220, defaultMaxTemp: 250, defaultBedMinTemp: 60, defaultBedMaxTemp: 80),
        Material(name: "TPU", defaultMinTemp: 210, defaultMaxTemp: 230, defaultBedMinTemp: 40, defaultBedMaxTemp: 60),
        Material(name: "ASA", defaultMinTemp: 240, defaultMaxTemp: 270, defaultBedMinTemp: 100, defaultBedMaxTemp: 110),
        Material(name: "PC", defaultMinTemp: 270, defaultMaxTemp: 310, defaultBedMinTemp: 80, defaultBedMaxTemp: 110),
        Material(name: "Nylon", defaultMinTemp: 240, defaultMaxTemp: 280, defaultBedMinTemp: 60, defaultBedMaxTemp: 100),
        Material(name: "PVA", defaultMinTemp: 180, defaultMaxTemp: 210, defaultBedMinTemp: 40, defaultBedMaxTemp: 60),
        Material(name: "HIPS", defaultMinTemp: 220, defaultMaxTemp: 260, defaultBedMinTemp: 100, defaultBedMaxTemp: 110),
        Material(name: "Other", defaultMinTemp: 200, defaultMaxTemp: 220, defaultBedMinTemp: 50, defaultBedMaxTemp: 70),
    ]

    static func getMaterial(_ name: String) -> Material? {
        return materials.first { $0.name.lowercased() == name.lowercased() }
    }
}
