import Testing
@testable import TitanTrack

struct WeightConventionTests {
    @Test func theBarIsPartOfTheWeight() {
        #expect(WeightConvention(equipment: "barbell", name: "") == .barAndPlates(defaultBar: 20))
        #expect(WeightConvention(equipment: "olympic barbell", name: "") == .barAndPlates(defaultBar: 20))
        #expect(WeightConvention(equipment: "ez barbell", name: "") == .barAndPlates(defaultBar: 10))
        #expect(WeightConvention(equipment: "dumbbell", name: "") == .oneDumbbell)
        #expect(WeightConvention(equipment: "leverage machine", name: "barbell-like machine") == .plain)
        // Before the catalog has loaded, the name decides.
        #expect(WeightConvention(equipment: "", name: "Barbell Bench Press") == .barAndPlates(defaultBar: 20))
    }

    @Test func explainsTheTotal() {
        #expect(WeightConvention.explanation(total: 40, bar: 20) == "40 kg = 20 kg bar + 10 kg per side")
        #expect(WeightConvention.explanation(total: 20, bar: 20) == "20 kg = the empty bar")
        #expect(WeightConvention.explanation(total: 15, bar: 20) == "15 kg is less than a 20 kg bar")
        #expect(WeightConvention.explanation(total: 15, bar: 0) == "Total weight of the bar")
        #expect(WeightConvention.explanation(total: 0, bar: 20) == "Log bar and plates together")
    }
}
