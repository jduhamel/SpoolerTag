import SwiftUI

struct SpoolmanDropdown: View {
    let filaments: [FilamentSpool]
    let selectedFilament: FilamentSpool?
    var onFilamentSelected: (FilamentSpool?) -> Void
    let spoolmanUrl: String
    let currentSpoolId: String?
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Select from Spoolman")
                .font(.caption)
                .foregroundStyle(.secondary)

            if isLoading {
                HStack {
                    ProgressView()
                        .controlSize(.small)
                    Text("Loading filaments...")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.secondary.opacity(0.5), lineWidth: 1)
                )
            } else {
                Menu {
                    Button("Clear Selection") {
                        onFilamentSelected(nil)
                    }

                    Divider()

                    ForEach(filaments) { filament in
                        Button(filamentDisplayName(filament)) {
                            onFilamentSelected(filament)
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedDisplayText)
                            .foregroundStyle(selectedFilament != nil ? .primary : .secondary)
                            .lineLimit(1)
                        Spacer()
                        if let idText = selectedIdText {
                            Divider()
                                .frame(height: 20)
                            Text(idText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.secondary, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(filaments.isEmpty)
            }
        }
        .task(id: currentSpoolId) {
            await lookupSpoolById()
        }
    }

    private var selectedDisplayText: String {
        if let filament = selectedFilament {
            return filamentDisplayName(filament)
        }
        return filaments.isEmpty ? "No filaments available" : "Select a filament"
    }

    private var selectedIdText: String? {
        if let id = selectedFilament?.id {
            return "Id#\(id)"
        }
        return nil
    }

    private func filamentDisplayName(_ filament: FilamentSpool) -> String {
        let parts = [
            filament.brand,
            filament.spoolmanName ?? "",
            filament.material,
        ].filter { !$0.isEmpty }
        return parts.joined(separator: " - ")
    }

    private func lookupSpoolById() async {
        guard let spoolId = currentSpoolId, !spoolId.isEmpty, !spoolmanUrl.isEmpty else {
            if currentSpoolId == nil {
                onFilamentSelected(nil)
            }
            return
        }

        let service = SpoolmanService(baseUrl: spoolmanUrl)
        if let found = await service.findFilamentBySpoolId(spoolId) {
            onFilamentSelected(found)
        } else {
            onFilamentSelected(nil)
        }
    }
}
