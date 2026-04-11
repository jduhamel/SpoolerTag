import SwiftUI

struct TemperatureControl: View {
    @Binding var value: String
    @Environment(\.colorScheme) private var colorScheme

    private var themeColors: AppThemeColors {
        AppTheme.colors(for: colorScheme)
    }

    var body: some View {
        HStack(spacing: 4) {
            Button {
                adjustTemperature(by: -5)
            } label: {
                Image(systemName: "minus")
                    .font(.body.weight(.bold))
            }
            .tint(themeColors.primary)

            TextField("0", text: Binding(
                get: { value },
                set: { newValue in
                    let filtered = newValue.filter(\.isNumber)
                    let clamped = String(filtered.prefix(3))
                    if let intVal = Int(clamped), intVal > 500 {
                        value = "500"
                    } else {
                        value = clamped
                    }
                }
            ))
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .frame(width: 70)
            .overlay(
                HStack(spacing: 0) {
                    Spacer()
                    Text("°C")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.trailing, 8)
                }
            )
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.secondary, lineWidth: 1)
            )

            Button {
                adjustTemperature(by: 5)
            } label: {
                Image(systemName: "plus")
                    .font(.body.weight(.bold))
            }
            .tint(themeColors.primary)
        }
    }

    private func adjustTemperature(by delta: Int) {
        let current = Int(value) ?? 0
        let newValue = min(500, max(0, current + delta))
        value = String(newValue)
    }
}
