import SwiftUI

/// The bordered, centred reps input of the set grid.
struct NumberField: View {
    let title: String
    @Binding var value: Int

    var body: some View {
        TextField(title, value: $value, format: .number)
            .keyboardType(.numberPad)
            .modifier(NumberFieldStyle())
    }
}
