import SwiftUI

struct MainScreen: View {
    @ObservedObject var viewModel: MainViewModel
    @Environment(\.colorScheme) private var colorScheme

    // Local form state
    @State private var filamentType = "PLA"
    @State private var customMaterial = ""
    @State private var variant = ""
    @State private var colorHex: String? = "FFFFFF"
    @State private var brand = "Generic"
    @State private var customBrand = ""
    @State private var minTemp: String
    @State private var maxTemp: String
    @State private var bedMinTemp: String
    @State private var bedMaxTemp: String
    @State private var lotNr: String

    init(viewModel: MainViewModel) {
        self.viewModel = viewModel
        let defaultMaterial = MaterialDatabase.getMaterial("PLA")
        _minTemp = State(initialValue: "\(defaultMaterial?.defaultMinTemp ?? 190)")
        _maxTemp = State(initialValue: "\(defaultMaterial?.defaultMaxTemp ?? 220)")
        _bedMinTemp = State(initialValue: "\(defaultMaterial?.defaultBedMinTemp ?? 40)")
        _bedMaxTemp = State(initialValue: "\(defaultMaterial?.defaultBedMaxTemp ?? 65)")
        _lotNr = State(initialValue: OpenSpoolData.generateLotNr())
    }

    private var currentColor: Color {
        if let hex = colorHex, !hex.isEmpty {
            return Color(hex: hex)
        }
        return .secondary
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 8) {
                    logoRow
                    cardSection
                    lotNumberRow
                    writeButton
                    readButton
                    instructionSection
                }
                .padding(.horizontal, 5)
                .padding(.bottom, 16)
            }
            .refreshable {
                viewModel.refreshSpools()
            }

            CustomSnackbar(
                message: viewModel.snackbarMessage,
                isVisible: viewModel.showSnackbar,
                onDismiss: { viewModel.dismissSnackbar() }
            )
        }
        .onChange(of: viewModel.dataVersion) { _ in
            updateFormFromReadData()
        }
    }

    // MARK: - Logo Row

    private var logoRow: some View {
        HStack {
            Spacer()
                .frame(width: 48)

            Spacer()

            SpoolPainterLogo(color: currentColor)

            Spacer()

            Button {
                viewModel.showSettings = true
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.title2)
                    .foregroundStyle(AppTheme.colors(for: colorScheme).primary)
            }
            .offset(x: 20, y: -60)
            .frame(width: 48)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Card Section

    private var cardSection: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                spoolmanSection
                filamentFormSection
                Spacer().frame(height: 10)
                temperatureSection
            }
            .padding(10)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 2)
        )
        .padding(.top, 15)
    }

    @ViewBuilder
    private var spoolmanSection: some View {
        if !viewModel.spools.isEmpty {
            SpoolmanDropdown(
                filaments: viewModel.spools,
                selectedFilament: viewModel.selectedSpool,
                onFilamentSelected: { filament in viewModel.handleFilamentSelection(filament) },
                spoolmanUrl: viewModel.spoolmanUrl,
                currentSpoolId: viewModel.currentSpoolId,
                isLoading: viewModel.isLoadingSpools
            )
            Spacer().frame(height: 16)
        } else if viewModel.isLoadingSpools {
            HStack(spacing: 8) {
                ProgressView()
                    .scaleEffect(0.8)
                Text("Loading Spoolman filaments...")
                    .font(.body)
            }
            .frame(maxWidth: .infinity)
            Spacer().frame(height: 16)
        } else {
            tipCard
            Spacer().frame(height: 16)
        }
    }

    private var tipCard: some View {
        Text("Connect Spoolman server in settings for easy filament selection")
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
    }

    private var filamentFormSection: some View {
        FilamentForm(
            filamentType: $filamentType,
            customMaterial: $customMaterial,
            variant: $variant,
            colorHex: $colorHex,
            brand: $brand,
            customBrand: $customBrand,
            onMaterialChange: { material, min, max, bedMin, bedMax in
                filamentType = material
                minTemp = min
                maxTemp = max
                bedMinTemp = bedMin
                bedMaxTemp = bedMax
            }
        )
    }

    private var temperatureSection: some View {
        TemperatureSection(
            nozzleMin: $minTemp,
            nozzleMax: $maxTemp,
            bedMin: $bedMinTemp,
            bedMax: $bedMaxTemp
        )
        .id(filamentType) // Force re-render on material change (matches Android key())
    }

    // MARK: - Lot Number

    private var lotNumberRow: some View {
        let hasSpoolmanLotNr = viewModel.selectedSpool?.lotNr != nil

        return HStack(spacing: 8) {
            OutlinedTextField(
                label: "Lot Number",
                text: hasSpoolmanLotNr
                    ? .constant(viewModel.selectedSpool?.lotNr ?? "")
                    : $lotNr,
                keyboardType: .asciiCapable,
                maxLength: 16,
                characterFilter: { input in
                    String(input.unicodeScalars.filter { scalar in
                        let c = Character(scalar)
                        return c.isHexDigit
                    }).uppercased()
                },
                disabled: hasSpoolmanLotNr
            )

            Button {
                lotNr = OpenSpoolData.generateLotNr()
            } label: {
                Text("Next Spool")
            }
            .buttonStyle(.borderedProminent)
            .clipShape(RoundedRectangle(cornerRadius: 17))
            .disabled(hasSpoolmanLotNr)
        }
    }

    // MARK: - Buttons

    private var writeButton: some View {
        Button {
            let materialName: String
            if filamentType == "Other" && !customMaterial.isEmpty {
                materialName = customMaterial
            } else {
                materialName = filamentType
            }

            let finalBrand: String
            if brand == "Other" && !customBrand.isEmpty {
                finalBrand = customBrand
            } else {
                finalBrand = brand
            }

            let data = OpenSpoolData(
                type: materialName,
                colorHex: colorHex,
                brand: finalBrand,
                minTemp: minTemp,
                maxTemp: maxTemp,
                bedMinTemp: bedMinTemp.isEmpty ? nil : bedMinTemp,
                bedMaxTemp: bedMaxTemp.isEmpty ? nil : bedMaxTemp,
                subtype: variant,
                spoolId: viewModel.selectedSpool?.id.map { String($0) },
                lotNr: viewModel.selectedSpool?.lotNr ?? (lotNr.isEmpty ? nil : lotNr)
            )

            viewModel.writeTag(data: data.toJson())
        } label: {
            Text("Write to NFC")
                .font(.headline)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .frame(height: 45)
        }
        .buttonStyle(.borderedProminent)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var readButton: some View {
        Button {
            viewModel.readTag()
        } label: {
            Text("Read NFC Tag")
                .font(.headline)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
        }
        .buttonStyle(.borderedProminent)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Instructions

    private var instructionSection: some View {
        VStack(spacing: 4) {
            Text("OpenSpool tag format")
                .font(.body)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 4)

            Text("""
                \u{2022} Configure your filament settings above
                \u{2022} Tap 'Write to NFC'
                \u{2022} Same spool = same Lot Number
                \u{2022} Use 'Read NFC Tag' to load existing settings
                """)
                .font(.subheadline)
        }
    }

    // MARK: - Data Sync

    private func updateFormFromReadData() {
        guard let data = viewModel.readData else { return }
        let spool = FilamentSpool.fromOpenSpool(data)
        filamentType = spool.material
        variant = spool.variant
        colorHex = spool.colorHex
        brand = spool.brand
        if let temp = spool.minTemp { minTemp = String(temp) }
        if let temp = spool.maxTemp { maxTemp = String(temp) }
        if let temp = spool.bedMinTemp { bedMinTemp = String(temp) }
        if let temp = spool.bedMaxTemp { bedMaxTemp = String(temp) }
        lotNr = data.lotNr ?? OpenSpoolData.generateLotNr()
    }
}
