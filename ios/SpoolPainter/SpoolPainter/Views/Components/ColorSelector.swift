import SwiftUI

struct ColorSelector: View {
    @Binding var selectedColor: String? // nil = no color
    @State private var showColorPicker = false
    @State private var hexInput = ""
    @State private var originalColor: String?
    @Environment(\.colorScheme) private var colorScheme

    private let commonColors: [(name: String, hex: String)] = [
        ("White", "FFFFFF"),
        ("Red", "FF0000"),
        ("Blue", "0000FF"),
        ("Green", "00FF00"),
        ("Yellow", "FFFF00"),
        ("Orange", "FFA500"),
        ("Pink", "FFC0CB"),
        ("Black", "000000"),
    ]

    private var displayValue: String {
        guard let color = selectedColor else { return "No Color" }
        return commonColors.first(where: { $0.hex == color })?.name ?? color
    }

    var body: some View {
        Menu {
            Button {
                selectedColor = nil
                hexInput = ""
            } label: {
                Label("No Color", systemImage: "circle.slash")
            }

            Divider()

            ForEach(commonColors, id: \.hex) { item in
                Button {
                    selectedColor = item.hex
                    hexInput = item.hex
                } label: {
                    Label {
                        Text(item.name)
                    } icon: {
                        Image(systemName: "circle.fill")
                            .foregroundStyle(Color(hex: item.hex))
                    }
                }
            }

            Divider()

            Button {
                originalColor = selectedColor
                hexInput = selectedColor ?? ""
                showColorPicker = true
            } label: {
                Label("Color Wheel", systemImage: "paintpalette")
            }
        } label: {
            HStack {
                // Leading color indicator
                if let color = selectedColor {
                    Circle()
                        .fill(Color(hex: color))
                        .frame(width: 24, height: 24)
                        .overlay(
                            Circle().stroke(Color.secondary, lineWidth: 1)
                        )
                } else {
                    NoColorIcon(size: 24)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Color")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(displayValue)
                        .foregroundStyle(.primary)
                        .fontWeight(.semibold)
                }

                Spacer()

                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.secondary, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showColorPicker) {
            colorPickerSheet
        }
    }

    // MARK: - Color Picker Sheet

    private var colorPickerSheet: some View {
        VStack(spacing: 12) {
            Text("Color Picker")
                .font(.headline)
                .foregroundStyle(.white)

            Divider()
                .background(Color.gray)

            // Hex input + color preview
            HStack(spacing: 4) {
                HStack(spacing: 4) {
                    Text("#")
                        .foregroundStyle(.white)
                    TextField("FF0000", text: Binding(
                        get: { hexInput },
                        set: { newValue in
                            let filtered = newValue
                                .filter { $0.isHexDigit }
                                .prefix(6)
                                .uppercased()
                            hexInput = String(filtered)
                            if filtered.count == 6 {
                                selectedColor = String(filtered)
                            }
                        }
                    ))
                    .textInputAutocapitalization(.characters)
                    .keyboardType(.asciiCapable)
                    .foregroundStyle(.white)
                    .fontWeight(.semibold)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.secondary, lineWidth: 1)
                )
                .frame(width: 150)

                // Color sample
                RoundedRectangle(cornerRadius: 8)
                    .fill(selectedColor != nil ? Color(hex: selectedColor!) : Color.clear)
                    .frame(width: 90, height: 50)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray, lineWidth: 1)
                    )
            }

            ColorWheelView(
                selectedColor: selectedColor ?? "FFFFFF",
                onColorSelected: { color in
                    selectedColor = color
                    hexInput = color
                }
            )

            Divider()
                .background(Color.gray)

            HStack(spacing: 12) {
                Button("Cancel") {
                    selectedColor = originalColor
                    hexInput = originalColor ?? ""
                    showColorPicker = false
                }
                .buttonStyle(.bordered)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Button("Done") {
                    showColorPicker = false
                }
                .buttonStyle(.borderedProminent)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(16)
        .background(Color(hex: "424242"))
        .presentationDetents([.medium, .large])
    }
}

// MARK: - No Color Icon

private struct NoColorIcon: View {
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let rect = CGRect(origin: .zero, size: canvasSize)
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(canvasSize.width, canvasSize.height) / 2 - 1

            // Circle outline
            context.stroke(
                Path(ellipseIn: CGRect(
                    x: center.x - radius,
                    y: center.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )),
                with: .color(.secondary),
                lineWidth: 1
            )

            // Diagonal line
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(
                        x: canvasSize.width * 0.15,
                        y: canvasSize.height * 0.85
                    ))
                    path.addLine(to: CGPoint(
                        x: canvasSize.width * 0.85,
                        y: canvasSize.height * 0.15
                    ))
                },
                with: .color(.secondary),
                lineWidth: 1.5
            )
        }
        .frame(width: size, height: size)
    }
}
