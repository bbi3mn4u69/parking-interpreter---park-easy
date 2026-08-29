//
//  ContentView.swift
//  Park Easy
//
//  Created by Phạm Quang Huy on 29/8/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var model = ParkingFlowModel()

    var body: some View {
        NavigationStack(path: $model.path) {
            CaptureScreen(model: model)
                .navigationDestination(for: ParkingRoute.self) { route in
                    switch route {
                    case .review:
                        ReviewScreen(model: model)
                    case .arrival:
                        ArrivalScreen(model: model)
                    case .duration:
                        DurationScreen(model: model)
                    case .result:
                        if let result = model.result,
                           let sign = model.selectedSign {
                            ResultScreen(model: model, sign: sign, result: result)
                        }
                    }
                }
        }
        .tint(.actionBlue)
    }
}

#Preview {
    ContentView()
}
//asdawdawd
