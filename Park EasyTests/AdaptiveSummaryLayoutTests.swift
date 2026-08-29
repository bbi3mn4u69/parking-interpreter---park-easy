import CoreGraphics
import Testing
@testable import Park_Easy

struct AdaptiveSummaryLayoutTests {
    @Test func `each summary pair independently chooses horizontal or stacked layout`() {
        let plan = SummaryLayoutCalculator.plan(
            measurements: [
                SummaryPairMeasurement(
                    label: CGSize(width: 60, height: 20),
                    value: CGSize(width: 100, height: 20)
                ),
                SummaryPairMeasurement(
                    label: CGSize(width: 120, height: 20),
                    value: CGSize(width: 100, height: 30)
                )
            ],
            availableWidth: 200,
            minimumHorizontalGap: 20,
            stackedSpacing: 4,
            rowSpacing: 12
        )

        #expect(plan.rows.count == 2)
        #expect(plan.rows[0].axis == .horizontal)
        #expect(plan.rows[0].labelOrigin == .zero)
        #expect(plan.rows[0].valueOrigin == CGPoint(x: 100, y: 0))
        #expect(plan.rows[1].axis == .stacked)
        #expect(plan.rows[1].labelOrigin == CGPoint(x: 0, y: 32))
        #expect(plan.rows[1].valueOrigin == CGPoint(x: 0, y: 56))
        #expect(plan.size == CGSize(width: 200, height: 86))
    }

    @Test func `empty summary has no height`() {
        let plan = SummaryLayoutCalculator.plan(
            measurements: [],
            availableWidth: 200,
            minimumHorizontalGap: 20,
            stackedSpacing: 4,
            rowSpacing: 12
        )

        #expect(plan.rows.isEmpty)
        #expect(plan.size == CGSize(width: 200, height: 0))
    }
}
