import SwiftUI

struct SettingsScreen: View {
    let spoolmanUrl: String
    let spoolmanSortBy: String
    var onSave: (String, String) -> Void
    var onBack: () -> Void

    @State private var tempUrl: String
    @State private var tempSort: String

    private let sortOptions: [(value: String, label: String)] = [
        ("", "None"),
        ("filament.vendor.name:asc", "Brand (A-Z)"),
        ("filament.material:asc", "Material (A-Z)"),
        ("last_used:desc", "Last Used"),
    ]

    init(
        spoolmanUrl: String,
        spoolmanSortBy: String,
        onSave: @escaping (String, String) -> Void,
        onBack: @escaping () -> Void
    ) {
        self.spoolmanUrl = spoolmanUrl
        self.spoolmanSortBy = spoolmanSortBy
        self.onSave = onSave
        self.onBack = onBack
        _tempUrl = State(initialValue: spoolmanUrl)
        _tempSort = State(initialValue: spoolmanSortBy)
    }

    private var selectedSortLabel: String {
        sortOptions.first { $0.value == tempSort }?.label ?? "None"
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                // URL Field
                VStack(alignment: .leading, spacing: 4) {
                    OutlinedTextField(
                        label: "Spoolman Server URL",
                        text: $tempUrl,
                        placeholder: "http://192.168.1.100:7912",
                        keyboardType: .URL,
                        maxLength: 150
                    )

                    HStack {
                        Text("Enter your local Spoolman server URL")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text("\(tempUrl.count)/150")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // Sort Picker
                VStack(alignment: .leading, spacing: 4) {
                    Text("Sort Spools By")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Picker("Sort Spools By", selection: $tempSort) {
                        ForEach(sortOptions, id: \.value) { option in
                            Text(option.label).tag(option.value)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.secondary, lineWidth: 1)
                    )
                }

                Spacer()

                // Action Buttons
                HStack(spacing: 16) {
                    Button {
                        onBack()
                    } label: {
                        Text("Cancel")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        onSave(tempUrl, tempSort)
                    } label: {
                        Text("Save")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(16)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        onBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                }
            }
        }
    }
}
