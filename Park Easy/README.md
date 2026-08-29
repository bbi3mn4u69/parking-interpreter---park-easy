# Park Easy — Parking Sign Interpreter

Park Easy is a five-screen SwiftUI prototype that helps a driver check a parking restriction for an intended arrival time and duration. The journey covers Capture, Review, Arrival, Duration, and Result. Camera and photo input feel realistic, but sign recognition is deliberately simulated with a local sample rule. Evaluation uses only in-memory state and local sample data; the app has no networking, database, account, or live parking data.

## Running the project

1. Open `Park Easy.xcodeproj` in Xcode 26.5 or a compatible newer version.
2. Select an iPhone simulator or a physical iPhone running the project deployment target.
3. Build and run the `Park Easy` scheme.

The iOS Simulator has no physical camera. If camera capture is unavailable or access is denied, the app presents a recoverable **Use Sample Sign** action. **Choose from Photos** opens the bundled gallery of four parsed sample signs, so the complete flow remains deterministic and offline. A physical device is required to validate real camera capture.

## Architecture and future evolution

The prototype currently has a deliberately small structure: SwiftUI views render the five screens, `ParkingFlowModel` owns journey state and navigation, value types model signs and results, and `ParkingRuleEvaluator` performs deterministic local evaluation. This is appropriate while all data is temporary and local.

If persistence and networking were added, I would introduce a feature-oriented data layer between the flow model and external systems:

```text
Views
  ↓
ParkingFlowModel
  ↓
ParkingRepository
  ├── Remote parking service
  └── Local persistence store
```

`ParkingRepository` would define the app-level operations the feature needs, such as retrieving rules and storing recent interpretations. A production implementation could coordinate an HTTP client and a local cache, while tests would supply a small in-memory implementation. Transport responses and database records would be mapped into the existing `ParkingSign` domain type at this boundary, keeping SwiftUI and parking evaluation independent of storage formats.

An alternative would be to call networking and persistence APIs directly from `ParkingFlowModel`. That is initially shorter, but it mixes navigation, presentation state, transport errors, caching, and data mapping in one type. As the app grows, that coupling would make isolated tests harder and changes to one data source more likely to affect unrelated screen behavior. A repository adds one justified abstraction while preserving the current evaluator and value models. It improves maintainability by centralising data-source policy and improves testability by keeping network and database timing outside deterministic flow and rule tests. It should be introduced only when those external data sources exist, rather than speculatively expanding the current prototype.

## AI Use Statement

OpenAI Codex was used to analyse the supplied specification and HTML reference, help implement the SwiftUI interface and local parking logic, create automated tests, and support accessibility and build verification. The student remains responsible for reviewing, understanding, testing, and explaining the submitted work.
