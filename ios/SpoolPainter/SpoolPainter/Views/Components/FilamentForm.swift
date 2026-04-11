import SwiftUI

struct FilamentForm: View {
    @Binding var filamentType: String
    @Binding var customMaterial: String
    @Binding var variant: String
    @Binding var colorHex: String?
    @Binding var brand: String
    @Binding var customBrand: String
    /// Callback: (material, minTemp, maxTemp, bedMinTemp, bedMaxTemp)
    var onMaterialChange: (String, String, String, String, String) -> Void

    var body: some View {
        VStack(spacing: 16) {
            MaterialSelector(
                selectedMaterial: $filamentType,
                customMaterial: $customMaterial,
                onMaterialSelected: onMaterialChange
            )

            OutlinedTextField(
                label: "Variant (Wood, Pro, HS, etc.)",
                text: $variant,
                placeholder: "Optional",
                autocapitalization: .words,
                maxLength: 25,
                characterFilter: { input in
                    var filtered = String(input.filter {
                        $0.isLetter || $0.isNumber || $0 == " " || $0 == "-" || $0 == "+"
                    }.prefix(25))
                    // Title case first character
                    if let first = filtered.first, first.isLowercase {
                        filtered = first.uppercased() + filtered.dropFirst()
                    }
                    return filtered
                }
            )

            ColorSelector(selectedColor: $colorHex)

            BrandSelector(
                selectedBrand: $brand,
                customBrand: $customBrand,
                onBrandSelected: { _ in }
            )
        }
    }
}
