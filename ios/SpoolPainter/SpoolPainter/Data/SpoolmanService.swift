import Foundation

class SpoolmanService {
    private let baseUrl: String
    private let session: URLSession
    private static let PAGE_SIZE = 10

    private var cachedFilaments: [FilamentSpool] = []
    private var lastFetchTime: Date?
    private let cacheTimeout: TimeInterval = 30

    init(baseUrl: String) {
        var url = baseUrl
        if !url.hasSuffix("/") {
            url += "/"
        }
        self.baseUrl = url

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 3
        config.timeoutIntervalForResource = 5
        self.session = URLSession(configuration: config)
    }

    func getFilaments(sortBy: String? = nil, forceRefresh: Bool = false) async -> [FilamentSpool] {
        // Return cached data if valid
        if !forceRefresh,
           let lastFetch = lastFetchTime,
           Date().timeIntervalSince(lastFetch) < cacheTimeout,
           !cachedFilaments.isEmpty {
            return cachedFilaments
        }

        var allSpools: [FilamentSpool] = []
        var offset = 0

        do {
            while true {
                var urlString = "\(baseUrl)api/v1/spool?limit=\(SpoolmanService.PAGE_SIZE)&offset=\(offset)"
                if let sortBy = sortBy, !sortBy.isEmpty {
                    urlString += "&sort=\(sortBy)"
                }

                guard let url = URL(string: urlString) else { break }

                let (data, _) = try await session.data(from: url)
                let decoder = JSONDecoder()
                let spools = try decoder.decode([SpoolmanSpool].self, from: data)

                if spools.isEmpty { break }

                let filaments = spools.map { FilamentSpool.fromSpoolman($0) }
                allSpools.append(contentsOf: filaments)

                if spools.count < SpoolmanService.PAGE_SIZE { break }
                offset += SpoolmanService.PAGE_SIZE
            }

            cachedFilaments = allSpools
            lastFetchTime = Date()
            return allSpools
        } catch {
            // Return cached data on error
            return cachedFilaments
        }
    }

    func findFilamentBySpoolId(_ spoolId: String) async -> FilamentSpool? {
        // Check cache first
        if let cached = cachedFilaments.first(where: { $0.id != nil && String($0.id!) == spoolId }) {
            return cached
        }

        // Fetch from API
        guard let url = URL(string: "\(baseUrl)api/v1/spool/\(spoolId)") else { return nil }

        do {
            let (data, _) = try await session.data(from: url)
            let decoder = JSONDecoder()
            let spool = try decoder.decode(SpoolmanSpool.self, from: data)
            return FilamentSpool.fromSpoolman(spool)
        } catch {
            return nil
        }
    }
}
