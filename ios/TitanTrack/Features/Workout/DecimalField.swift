import SwiftUI

/// The bordered, centred weight input of the set grid.
struct DecimalField: View {
    let title: String
    @Binding var value: Double

    var body: some View {
        TextField(title, value: $value, format: .number)
            .keyboardType(.decimalPad)
            .modifier(NumberFieldStyle())
    }
}
