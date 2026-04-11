import SwiftUI

struct TemperatureSection: View {
    @Binding var nozzleMin: String
    @Binding var nozzleMax: String
    @Binding var bedMin: String
    @Binding var bedMax: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Temperature")
                .font(.title3)
                .fontWeight(.medium)

            temperatureRow(label: "Nozzle", minValue: $nozzleMin, maxValue: $nozzleMax)
            temperatureRow(label: "Bed", minValue: $bedMin, maxValue: $bedMax)
        }
    }

    private func temperatureRow(label: String, minValue: Binding<String>, maxValue: Binding<String>) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .frame(width: 60, alignment: .leading)

            TemperatureControl(value: minValue)
            TemperatureControl(value: maxValue)
        }
    }
}
