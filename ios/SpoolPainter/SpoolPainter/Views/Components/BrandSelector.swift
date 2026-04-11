import SwiftUI

struct BrandSelector: View {
    @Binding var selectedBrand: String
    @Binding var customBrand: String
    var onBrandSelected: (String) -> Void

    private var isOther: Bool {
        selectedBrand == "Other"
    }

    var body: some View {
        HStack(spacing: 8) {
            if isOther {
                brandPicker
                    .frame(width: 120)

                OutlinedTextField(
                    label: "Custom Brand",
                    text: $customBrand,
                    placeholder: "e.g. Prusa",
                    autocapitalization: .words,
                    maxLength: 10,
                    characterFilter: { input in
                        var filtered = String(input.filter {
                            $0.isLetter || $0.isNumber || $0 == " " || $0 == "." || $0 == "-"
                        }.prefix(10))
                        // Title case first character
                        if let first = filtered.first, first.isLowercase {
                            filtered = first.uppercased() + filtered.dropFirst()
                        }
                        return filtered
                    }
                )
            } else {
                brandPicker
            }
        }
    }

    private var brandPicker: some View {
        Menu {
            ForEach(BrandDatabase.brands, id: \.self) { brand in
                Button(brand) {
                    selectedBrand = brand
                    onBrandSelected(brand)
                }
            }
        } label: {
            HStack {
                Text(selectedBrand.isEmpty ? "Brand" : selectedBrand)
                    .foregroundStyle(selectedBrand.isEmpty ? .secondary : .primary)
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
