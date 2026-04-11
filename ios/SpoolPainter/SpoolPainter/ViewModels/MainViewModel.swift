import Foundation

@MainActor
class MainViewModel: ObservableObject {
    // UI State
    @Published var readData: OpenSpoolData?
    @Published var currentSpoolId: String?
    @Published var dataVersion: Int = 0
    @Published var snackbarMessage: String = ""
    @Published var showSnackbar: Bool = false
    @Published var showSettings: Bool = false

    // Spoolman State
    @Published var spoolmanUrl: String = ""
    @Published var spools: [FilamentSpool] = []
    @Published var selectedSpool: FilamentSpool?
    @Published var isLoadingSpools: Bool = false
    @Published var spoolmanSortBy: String = ""

    private let settingsManager = SettingsManager()
    private let nfcService = NFCService()

    func loadSettings() {
        spoolmanUrl = settingsManager.spoolmanUrl
        spoolmanSortBy = settingsManager.spoolmanSortBy
        if isValidSpoolmanUrl(spoolmanUrl) {
            loadSpoolmanFilaments()
        }
    }

    func handleNfcTagDetected(_ data: String?) {
        guard let data = data, let openSpool = OpenSpoolData.fromJson(data) else { return }
        readData = openSpool
        currentSpoolId = openSpool.spoolId
        if currentSpoolId == nil {
            selectedSpool = nil
        }
        dataVersion += 1
    }

    func showSnackbarMessage(_ message: String) {
        snackbarMessage = message
        showSnackbar = true
    }

    func dismissSnackbar() {
        showSnackbar = false
    }

    func handleSettingsSave(url: String, sort: String) {
        spoolmanUrl = url
        spoolmanSortBy = sort
        settingsManager.spoolmanUrl = url
        settingsManager.spoolmanSortBy = sort
        if isValidSpoolmanUrl(url) {
            loadSpoolmanFilaments()
        }
        showSettings = false
    }

    func handleFilamentSelection(_ filament: FilamentSpool?) {
        selectedSpool = filament
        if let filament = filament {
            readData = OpenSpoolData.toOpenSpoolData(filament)
        } else {
            readData = nil
        }
        dataVersion += 1
    }

    func refreshSpools() {
        if isValidSpoolmanUrl(spoolmanUrl) {
            loadSpoolmanFilaments()
        }
    }

    func writeTag(data: String) {
        Task {
            do {
                try await nfcService.writeTag(data: data)
                showSnackbarMessage("Successfully wrote to tag!")
            } catch {
                showSnackbarMessage("Write failed - try again")
            }
        }
    }

    func readTag() {
        Task {
            do {
                let data = try await nfcService.readTag()
                handleNfcTagDetected(data)
                showSnackbarMessage("Tag read successfully!")
            } catch {
                showSnackbarMessage("Read failed - try again")
            }
        }
    }

    private func isValidSpoolmanUrl(_ url: String) -> Bool {
        url != "http://192.168.1." && !url.isEmpty
    }

    private func loadSpoolmanFilaments() {
        isLoadingSpools = true
        Task {
            let service = SpoolmanService(baseUrl: spoolmanUrl)
            spools = await service.getFilaments(
                sortBy: spoolmanSortBy.isEmpty ? nil : spoolmanSortBy,
                forceRefresh: true
            )
            isLoadingSpools = false
        }
    }
}
