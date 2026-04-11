import SwiftUI

struct ColorWheelView: View {
    let selectedColor: String
    var onColorSelected: (String) -> Void

    @State private var hue: Double = 0
    @State private var saturation: Double = 1
    @State private var brightness: Double = 1

    private let wheelDiameter: CGFloat = 160

    var body: some View {
        VStack(spacing: 16) {
            // HSV Color Wheel
            ZStack {
                Canvas { context, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    let maxRadius = min(size.width, size.height) / 2

                    for angle in stride(from: 0, through: 360, by: 2) {
                        for r in stride(from: 0, through: Int(maxRadius), by: 4) {
                            let sat = Double(r) / Double(maxRadius)
                            let color = Color(
                                hue: Double(angle) / 360.0,
                                saturation: sat,
                                brightness: brightness
                            )
                            let rad = Double(angle) * .pi / 180.0
                            let x = center.x + CGFloat(r) * cos(rad)
                            let y = center.y + CGFloat(r) * sin(rad)

                            context.fill(
                                Path(ellipseIn: CGRect(x: x - 2, y: y - 2, width: 4, height: 4)),
                                with: .color(color)
                            )
                        }
                    }

                    // Draw selector ring
                    let selectorRadius = saturation * Double(maxRadius)
                    let selectorRad = hue * .pi / 180.0
                    let selectorX = center.x + CGFloat(selectorRadius) * cos(selectorRad)
                    let selectorY = center.y + CGFloat(selectorRadius) * sin(selectorRad)
                    let selectorCenter = CGPoint(x: selectorX, y: selectorY)

                    // White ring
                    context.stroke(
                        Path(ellipseIn: CGRect(
                            x: selectorCenter.x - 12,
                            y: selectorCenter.y - 12,
                            width: 24,
                            height: 24
                        )),
                        with: .color(.white),
                        lineWidth: 3
                    )

                    // Inner filled circle showing current color
                    let currentColor = Color(hue: hue / 360.0, saturation: saturation, brightness: brightness)
                    context.fill(
                        Path(ellipseIn: CGRect(
                            x: selectorCenter.x - 8,
                            y: selectorCenter.y - 8,
                            width: 16,
                            height: 16
                        )),
                        with: .color(currentColor)
                    )
                }
                .frame(width: wheelDiameter, height: wheelDiameter)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            handleWheelDrag(at: drag.location)
                        }
                )
            }
            .frame(width: wheelDiameter + 20, height: wheelDiameter + 20)

            // Brightness slider
            VStack(alignment: .leading, spacing: 8) {
                Text("Brightness")
                    .font(.callout)
                    .fontWeight(.medium)

                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.black)
                        .frame(width: 20, height: 20)

                    Slider(value: $brightness, in: 0...1) { _ in
                        emitColor()
                    }
                    .tint(.primary)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.gray, lineWidth: 1)
                        )
                }
            }
        }
        .onAppear {
            initializeFromHex(selectedColor)
        }
        .onChange(of: selectedColor) { newValue in
            initializeFromHex(newValue)
        }
    }

    private func handleWheelDrag(at location: CGPoint) {
        let center = CGPoint(x: wheelDiameter / 2, y: wheelDiameter / 2)
        let dx = Double(location.x - center.x)
        let dy = Double(location.y - center.y)
        let distance = sqrt(dx * dx + dy * dy)
        let maxRadius = Double(wheelDiameter / 2)

        let clampedDistance = min(distance, maxRadius)
        var angle = atan2(dy, dx) * 180.0 / .pi
        if angle < 0 { angle += 360 }

        hue = angle
        saturation = clampedDistance / maxRadius
        emitColor()
    }

    private func emitColor() {
        let hex = hsvToHex(h: hue, s: saturation, v: brightness)
        onColorSelected(hex)
    }

    private func initializeFromHex(_ hex: String) {
        guard hex.count == 6 else { return }
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        guard scanner.scanHexInt64(&rgb) else { return }

        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0

        let maxC = max(r, g, b)
        let minC = min(r, g, b)
        let delta = maxC - minC

        brightness = Double(maxC)
        saturation = maxC == 0 ? 0 : Double(delta / maxC)

        if delta == 0 {
            hue = 0
        } else if maxC == r {
            hue = 60.0 * Double(((g - b) / delta).truncatingRemainder(dividingBy: 6))
        } else if maxC == g {
            hue = 60.0 * Double((b - r) / delta + 2)
        } else {
            hue = 60.0 * Double((r - g) / delta + 4)
        }
        if hue < 0 { hue += 360 }
    }

    private func hsvToHex(h: Double, s: Double, v: Double) -> String {
        let c = v * s
        let x = c * (1 - abs((h / 60.0).truncatingRemainder(dividingBy: 2) - 1))
        let m = v - c

        let (r1, g1, b1): (Double, Double, Double)
        switch h {
        case 0..<60:    (r1, g1, b1) = (c, x, 0)
        case 60..<120:  (r1, g1, b1) = (x, c, 0)
        case 120..<180: (r1, g1, b1) = (0, c, x)
        case 180..<240: (r1, g1, b1) = (0, x, c)
        case 240..<300: (r1, g1, b1) = (x, 0, c)
        default:        (r1, g1, b1) = (c, 0, x)
        }

        let r = Int((r1 + m) * 255)
        let g = Int((g1 + m) * 255)
        let b = Int((b1 + m) * 255)

        return String(format: "%02X%02X%02X", r, g, b)
    }
}
