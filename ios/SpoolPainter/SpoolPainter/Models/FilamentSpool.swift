import Foundation

struct FilamentSpool: Identifiable {
    let id: Int?
    let material: String
    let variant: String
    let brand: String
    let colorHex: String?
    let minTemp: Int?
    let maxTemp: Int?
    let bedMinTemp: Int?
    let bedMaxTemp: Int?
    let remainingWeight: Float?
    let usedWeight: Float
    let location: String?
    let lotNr: String?
    let archived: Bool
    let spoolmanName: String?

    var displayName: String {
        variant.isEmpty ? material : "\(material) \(variant)"
    }

    init(
        id: Int? = nil,
        material: String,
        variant: String = "",
        brand: String,
        colorHex: String? = nil,
        minTemp: Int? = nil,
        maxTemp: Int? = nil,
        bedMinTemp: Int? = nil,
        bedMaxTemp: Int? = nil,
        remainingWeight: Float? = nil,
        usedWeight: Float = 0,
        location: String? = nil,
        lotNr: String? = nil,
        archived: Bool = false,
        spoolmanName: String? = nil
    ) {
        self.id = id
        self.material = material
        self.variant = variant
        self.brand = brand
        self.colorHex = colorHex
        self.minTemp = minTemp
        self.maxTemp = maxTemp
        self.bedMinTemp = bedMinTemp
        self.bedMaxTemp = bedMaxTemp
        self.remainingWeight = remainingWeight
        self.usedWeight = usedWeight
        self.location = location
        self.lotNr = lotNr
        self.archived = archived
        self.spoolmanName = spoolmanName
    }

    static func fromSpoolman(_ spool: SpoolmanSpool) -> FilamentSpool {
        let filament = spool.filament
        let materialName = filament.material
        let dbMaterial = MaterialDatabase.getMaterial(materialName)

        // Extruder temp logic
        let minTemp: Int?
        let maxTemp: Int?
        if let mat = dbMaterial, let extruderTemp = filament.settingsExtruderTemp {
            if extruderTemp >= mat.defaultMinTemp && extruderTemp <= mat.defaultMaxTemp {
                minTemp = mat.defaultMinTemp
                maxTemp = mat.defaultMaxTemp
            } else {
                minTemp = extruderTemp
                maxTemp = extruderTemp + 20
            }
        } else if let extruderTemp = filament.settingsExtruderTemp {
            minTemp = extruderTemp
            maxTemp = extruderTemp + 20
        } else {
            minTemp = dbMaterial?.defaultMinTemp
            maxTemp = dbMaterial?.defaultMaxTemp
        }

        // Bed temp logic
        let bedMinTemp: Int?
        let bedMaxTemp: Int?
        if let mat = dbMaterial, let bedTemp = filament.settingsBedTemp {
            if bedTemp >= mat.defaultBedMinTemp && bedTemp <= mat.defaultBedMaxTemp {
                bedMinTemp = mat.defaultBedMinTemp
                bedMaxTemp = mat.defaultBedMaxTemp
            } else {
                bedMinTemp = bedTemp
                bedMaxTemp = bedTemp + 10
            }
        } else if let bedTemp = filament.settingsBedTemp {
            bedMinTemp = bedTemp
            bedMaxTemp = bedTemp + 10
        } else {
            bedMinTemp = dbMaterial?.defaultBedMinTemp
            bedMaxTemp = dbMaterial?.defaultBedMaxTemp
        }

        return FilamentSpool(
            id: spool.id,
            material: materialName,
            variant: "",
            brand: filament.vendor?.name ?? "Unknown",
            colorHex: filament.colorHex?.isEmpty == false ? filament.colorHex : nil,
            minTemp: minTemp,
            maxTemp: maxTemp,
            bedMinTemp: bedMinTemp,
            bedMaxTemp: bedMaxTemp,
            remainingWeight: spool.remainingWeight,
            usedWeight: spool.usedWeight,
            location: spool.location,
            lotNr: spool.lotNr,
            archived: spool.archived,
            spoolmanName: filament.name
        )
    }

    static func fromOpenSpool(_ data: OpenSpoolData) -> FilamentSpool {
        let materialData = MaterialDatabase.getMaterial(data.type)
        let variant = (data.subtype != "Basic") ? data.subtype : ""

        return FilamentSpool(
            id: data.spoolId.flatMap { Int($0) },
            material: data.type,
            variant: variant,
            brand: data.brand,
            colorHex: data.colorHex,
            minTemp: Int(data.minTemp) ?? materialData?.defaultMinTemp,
            maxTemp: Int(data.maxTemp) ?? materialData?.defaultMaxTemp,
            bedMinTemp: data.bedMinTemp.flatMap { Int($0) } ?? materialData?.defaultBedMinTemp,
            bedMaxTemp: data.bedMaxTemp.flatMap { Int($0) } ?? materialData?.defaultBedMaxTemp,
            spoolmanName: ""
        )
    }
}
