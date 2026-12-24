import Foundation
import Testing
@testable import TitanTrack

struct WeightFormatTests {
    @Test func dropsFloatingPointLeftovers() {
        let volume = 28.1 * 10 + 41.3 * 11 + 41.3 * 11 + 2.3 * 12

        #expect("\(volume)" != "1217.2") // the raw sum really is messy
        #expect(WeightFormat.kilograms(volume) == "\(1217.2.formatted()) kg")
        #expect(WeightFormat.kilograms(4002.00000005) == "\(4002.formatted()) kg")
    }

    @Test func keepsOneDecimalAndNoTrailingZeros() {
        #expect(WeightFormat.kilograms(70) == "70 kg")
        #expect(WeightFormat.number(69.5) == 69.5.formatted())
        #expect(WeightFormat.number(33_216.4, maxDecimals: 0) == 33_216.formatted())
    }

    @Test(arguments: [(0.0, "0"), (500, "500"), (12_000, "12k")])
    func shortensAxisTicks(value: Double, expected: String) {
        #expect(WeightFormat.compact(value) == expected)
    }
}
