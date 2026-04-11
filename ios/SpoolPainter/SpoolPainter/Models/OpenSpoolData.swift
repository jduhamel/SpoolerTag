import Foundation

struct OpenSpoolData {
    var protocolName: String = "openspool"
    var version: String = "1.0"
    var type: String
    var colorHex: String?
    var brand: String
    var minTemp: String
    var maxTemp: String
    var bedMinTemp: String?
    var bedMaxTemp: String?
    var subtype: String = "Basic"
    var spoolId: String?
    var lotNr: String?

    func toJson() -> String {
        var dict: [(String, String)] = []
        dict.append(("protocol", protocolName))
        dict.append(("version", version))
        dict.append(("type", type))
        dict.append(("color_hex", colorHex ?? ""))
        dict.append(("brand", brand))
        dict.append(("min_temp", minTemp))
        dict.append(("max_temp", maxTemp))

        if let bedMinTemp = bedMinTemp {
            dict.append(("bed_min_temp", bedMinTemp))
        }
        if let bedMaxTemp = bedMaxTemp {
            dict.append(("bed_max_temp", bedMaxTemp))
        }
        if !subtype.isEmpty {
            dict.append(("subtype", subtype))
        }
        if let spoolId = spoolId {
            dict.append(("spool_id", spoolId))
        }
        if let lotNr = lotNr {
            dict.append(("lot_nr", lotNr))
        }

        // Build JSON manually to preserve key ordering and match Android output (all values as strings)
        var parts: [String] = []
        for (key, value) in dict {
            let escaped = value
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
            parts.append("\"\(key)\":\"\(escaped)\"")
        }
        return "{" + parts.joined(separator: ",") + "}"
    }

    static func fromJson(_ json: String) -> OpenSpoolData? {
        // Strip leading non-{ characters (language prefix)
        guard let braceIndex = json.firstIndex(of: "{") else { return nil }
        let trimmed = String(json[braceIndex...])

        guard let data = trimmed.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        // Validate protocol
        guard let proto = obj["protocol"] as? String, proto == "openspool" else {
            return nil
        }

        let type = obj["type"] as? String ?? "Unknown"
        let brand = obj["brand"] as? String ?? "Unknown"
        let colorHex = obj["color_hex"] as? String
        let subtype = obj["subtype"] as? String ?? "Basic"
        let spoolId = obj["spool_id"] as? String
        let lotNr = obj["lot_nr"] as? String
        let version = obj["version"] as? String ?? "1.0"

        // Temps — Android stores as strings; handle both string and number from JSON
        let material = MaterialDatabase.getMaterial(type)
        let minTemp = stringValue(obj["min_temp"]) ?? "\(material?.defaultMinTemp ?? 200)"
        let maxTemp = stringValue(obj["max_temp"]) ?? "\(material?.defaultMaxTemp ?? 220)"
        let bedMinTempRaw = stringValue(obj["bed_min_temp"])
        let bedMaxTempRaw = stringValue(obj["bed_max_temp"])

        return OpenSpoolData(
            protocolName: proto,
            version: version,
            type: type,
            colorHex: (colorHex?.isEmpty ?? true) ? nil : colorHex,
            brand: brand,
            minTemp: minTemp,
            maxTemp: maxTemp,
            bedMinTemp: bedMinTempRaw,
            bedMaxTemp: bedMaxTempRaw,
            subtype: subtype,
            spoolId: spoolId,
            lotNr: lotNr
        )
    }

    static func generateLotNr() -> String {
        let uuid = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        return String(uuid.prefix(9)).uppercased()
    }

    static func toOpenSpoolData(_ spool: FilamentSpool) -> OpenSpoolData {
        return OpenSpoolData(
            type: spool.displayName,
            colorHex: spool.colorHex,
            brand: spool.brand,
            minTemp: "\(spool.minTemp ?? 200)",
            maxTemp: "\(spool.maxTemp ?? 220)",
            bedMinTemp: spool.bedMinTemp.map { String($0) },
            bedMaxTemp: spool.bedMaxTemp.map { String($0) },
            spoolId: spool.id.map { String($0) },
            lotNr: spool.lotNr
        )
    }

    /// Extract a string value from a JSON value that could be String or Number
    private static func stringValue(_ value: Any?) -> String? {
        if let str = value as? String, !str.isEmpty {
            return str
        }
        if let num = value as? NSNumber {
            return num.stringValue
        }
        return nil
    }
}
