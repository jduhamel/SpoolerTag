import SwiftUI

struct MaterialSelector: View {
    @Binding var selectedMaterial: String
    @Binding var customMaterial: String
    /// Callback: (material, minTemp, maxTemp, bedMinTemp, bedMaxTemp)
    var onMaterialSelected: (String, String, String, String, String) -> Void

    private var isOther: Bool {
        selectedMaterial == "Other"
    }

    var body: some View {
        HStack(spacing: 8) {
            if isOther {
                materialPicker
                    .frame(width: 120)

                OutlinedTextField(
                    label: "Custom Material",
                    text: $customMaterial,
                    placeholder: "e.g. CF-PLA",
                    autocapitalization: .characters,
                    maxLength: 8,
                    characterFilter: { input in
                        String(input.filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "+" }
                            .prefix(8))
                            .uppercased()
                    }
                )
            } else {
                materialPicker
            }
        }
    }

    private var materialPicker: some View {
        Menu {
            ForEach(MaterialDatabase.materials, id: \.name) { material in
                Button(material.name) {
                    selectedMaterial = material.name
                    onMaterialSelected(
                        material.name,
                        String(material.defaultMinTemp),
                        String(material.defaultMaxTemp),
                        String(material.defaultBedMinTemp),
                        String(material.defaultBedMaxTemp)
                    )
                }
            }
        } label: {
            HStack {
                Text(selectedMaterial.isEmpty ? "Material" : selectedMaterial)
                    .foregroundStyle(selectedMaterial.isEmpty ? .secondary : .primary)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.secondary, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
