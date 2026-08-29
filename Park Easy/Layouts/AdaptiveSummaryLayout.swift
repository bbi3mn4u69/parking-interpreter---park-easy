import SwiftUI

nonisolated struct SummaryPairMeasurement: Equatable {
    let label: CGSize
    let value: CGSize
}

nonisolated enum SummaryPairAxis: Equatable {
    case horizontal
    case stacked
}

nonisolated struct SummaryPairPlacement: Equatable {
    let axis: SummaryPairAxis
    let labelOrigin: CGPoint
    let valueOrigin: CGPoint
}

nonisolated struct SummaryLayoutPlan: Equatable {
    let rows: [SummaryPairPlacement]
    let size: CGSize
}

nonisolated enum SummaryLayoutCalculator {
    static func plan(
        measurements: [SummaryPairMeasurement],
        availableWidth: CGFloat,
        minimumHorizontalGap: CGFloat,
        stackedSpacing: CGFloat,
        rowSpacing: CGFloat
    ) -> SummaryLayoutPlan {
        var rows: [SummaryPairPlacement] = []
        var currentY: CGFloat = 0

        for (index, measurement) in measurements.enumerated() {
            let fitsHorizontally = measurement.label.width
                + minimumHorizontalGap
                + measurement.value.width <= availableWidth

            if fitsHorizontally {
                let valueX = max(
                    measurement.label.width + minimumHorizontalGap,
                    availableWidth - measurement.value.width
                )
                rows.append(SummaryPairPlacement(
                    axis: .horizontal,
                    labelOrigin: CGPoint(x: 0, y: currentY),
                    valueOrigin: CGPoint(x: valueX, y: currentY)
                ))
                currentY += max(measurement.label.height, measurement.value.height)
            } else {
                rows.append(SummaryPairPlacement(
                    axis: .stacked,
                    labelOrigin: CGPoint(x: 0, y: currentY),
                    valueOrigin: CGPoint(
                        x: 0,
                        y: currentY + measurement.label.height + stackedSpacing
                    )
                ))
                currentY += measurement.label.height + stackedSpacing + measurement.value.height
            }

            if index < measurements.index(before: measurements.endIndex) {
                currentY += rowSpacing
            }
        }

        return SummaryLayoutPlan(
            rows: rows,
            size: CGSize(width: availableWidth, height: currentY)
        )
    }
}

// 3.1 Layout problem: every label/value pair must measure itself and independently
// switch from one line to a stack when its content cannot fit the available width.
// 3.2 Alternative: GeometryReader could switch the whole summary at one width, but
// that makes sizing indirect and cannot adapt rows separately. This Layout measures
// the real subviews, keeps the behavior reusable, and avoids device-specific cutoffs.
struct AdaptiveSummaryLayout: Layout {
    var minimumHorizontalGap: CGFloat = 20
    var stackedSpacing: CGFloat = 4
    var rowSpacing: CGFloat = 20

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let measurements = pairMeasurements(for: subviews)
        let naturalWidth = measurements.map {
            $0.label.width + minimumHorizontalGap + $0.value.width
        }.max() ?? 0
        let width = proposal.width ?? naturalWidth

        return SummaryLayoutCalculator.plan(
            measurements: measurements,
            availableWidth: width,
            minimumHorizontalGap: minimumHorizontalGap,
            stackedSpacing: stackedSpacing,
            rowSpacing: rowSpacing
        ).size
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let measurements = pairMeasurements(for: subviews)
        let plan = SummaryLayoutCalculator.plan(
            measurements: measurements,
            availableWidth: bounds.width,
            minimumHorizontalGap: minimumHorizontalGap,
            stackedSpacing: stackedSpacing,
            rowSpacing: rowSpacing
        )

        for (rowIndex, row) in plan.rows.enumerated() {
            let labelIndex = rowIndex * 2
            let valueIndex = labelIndex + 1
            subviews[labelIndex].place(
                at: CGPoint(
                    x: bounds.minX + row.labelOrigin.x,
                    y: bounds.minY + row.labelOrigin.y
                ),
                anchor: .topLeading,
                proposal: .unspecified
            )
            subviews[valueIndex].place(
                at: CGPoint(
                    x: bounds.minX + row.valueOrigin.x,
                    y: bounds.minY + row.valueOrigin.y
                ),
                anchor: .topLeading,
                proposal: .unspecified
            )
        }
    }

    private func pairMeasurements(for subviews: Subviews) -> [SummaryPairMeasurement] {
        stride(from: 0, to: subviews.count - 1, by: 2).map { index in
            SummaryPairMeasurement(
                label: subviews[index].sizeThatFits(.unspecified),
                value: subviews[index + 1].sizeThatFits(.unspecified)
            )
        }
    }
}
