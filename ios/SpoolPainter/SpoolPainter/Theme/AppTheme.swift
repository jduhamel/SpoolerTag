import SwiftUI

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255.0,
            green: Double((rgb >> 8) & 0xFF) / 255.0,
            blue: Double(rgb & 0xFF) / 255.0
        )
    }

    static let goldenrod = Color(red: 0.722, green: 0.525, blue: 0.043) // #B8860B
    static let gold = Color(red: 1.0, green: 0.843, blue: 0.0) // #FFD700
}

// MARK: - App Theme Colors

struct AppThemeColors {
    let primary: Color
    let onPrimary: Color
    let primaryContainer: Color
    let onPrimaryContainer: Color

    static let light = AppThemeColors(
        primary: Color(hex: "B8860B"),
        onPrimary: .white,
        primaryContainer: Color(hex: "FFD700"),
        onPrimaryContainer: Color(hex: "1F1A00")
    )

    static let dark = AppThemeColors(
        primary: Color(hex: "FFD700"),
        onPrimary: Color(hex: "1F1A00"),
        primaryContainer: Color(hex: "B8860B"),
        onPrimaryContainer: .white
    )
}

struct AppTheme {
    @Environment(\.colorScheme) static var colorScheme

    static func colors(for scheme: ColorScheme) -> AppThemeColors {
        scheme == .dark ? .dark : .light
    }
}

// MARK: - Outlined Text Field Style

struct OutlinedTextFieldModifier: ViewModifier {
    var label: String? = nil
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.secondary, lineWidth: 1)
            )
    }
}

extension View {
    func outlinedTextField(label: String? = nil, cornerRadius: CGFloat = 20) -> some View {
        modifier(OutlinedTextFieldModifier(label: label, cornerRadius: cornerRadius))
    }
}

// MARK: - Outlined Text Field View

/// A reusable outlined text field matching the Android OutlinedTextField pattern
/// with a floating label and 20pt rounded corners.
struct OutlinedTextField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .never
    var maxLength: Int? = nil
    var characterFilter: ((String) -> String)? = nil
    var cornerRadius: CGFloat = 20
    var disabled: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            TextField(placeholder, text: Binding(
                get: { text },
                set: { newValue in
                    var filtered = newValue
                    if let filter = characterFilter {
                        filtered = filter(filtered)
                    }
                    if let max = maxLength {
                        filtered = String(filtered.prefix(max))
                    }
                    text = filtered
                }
            ))
            .keyboardType(keyboardType)
            .textInputAutocapitalization(autocapitalization)
            .disabled(disabled)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.secondary, lineWidth: 1)
            )
        }
    }
}
