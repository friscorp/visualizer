# OfficeDesigner — Claude Code Context

## What this is
iOS app for office interior design using AR. Users scan rooms with RoomPlan, save a room model, manually correct dimensions, import furniture from product URLs, and arrange layouts in a 2D top-down editor. Future phases add AR viewing and desktop 3D visualization.

## Target use case
Designing a 13 ft × 11 ft office/guest room with a queen Murphy bed, an existing 53 × 29 in sit-stand desk, window/closet constraints, and multiple saved layout options.

## Tech stack
- SwiftUI + UIKit bridge (RoomPlan requires UIViewController)
- RoomPlan for room scanning (requires LiDAR iPhone 12 Pro or newer)
- ARKit + RealityKit (Phase 5 AR placement)
- Local storage: JSON files in app Documents directory via `RoomStore`
- No backend required for Phase 1–2

## Project structure
```
MyApp/
  ContentView.swift       — @main App entry
  Models/
    Room.swift            — Room, Dimensions, RoomFeature, FeatureKind
    Product.swift         — Product, ProductDimensions
    Layout.swift          — Layout, Placement
  Persistence/
    RoomStore.swift       — @Observable store, JSON read/write
  Screens/
    RoomsListView.swift   — root nav, scan button
    RoomScanView.swift    — UIViewControllerRepresentable for RoomPlan
    RoomSummaryView.swift — dimensions, features, layouts list
```

## Data model conventions
- Dimensions stored in **meters** (RoomPlan native), displayed in **inches/feet** in UI
- `Product.dimensionConfidence < 0.8` should show a warning in the UI
- `Room.id` (UUID) is the navigation value for `NavigationStack`
- Layouts reference rooms by `roomID: UUID`

## Key invariants
- Room must be saved before a Layout can be created for it
- `RoomStore.save()` is called after every mutation
- `Product.isManuallyEntered = true` for hand-typed products (no URL import)

## Phases
| Phase | Goal | Status |
|-------|------|--------|
| 1 | Scan → save → summary | **Done** |
| 2 | Manual correction screen | TODO |
| 3 | Product URL import + AI extraction backend | TODO |
| 4 | Top-down 2D layout editor | TODO |
| 5 | AR view (ARKit/RealityKit boxes) | TODO |
| 6 | Desktop 3D viewer (Three.js) | TODO |
| 7 | MCP server | TODO |

## Build notes
- Deployment target: iOS 17.0 (RoomPlan 16+, @Observable 17+)
- `NSCameraUsageDescription` added to Info.plist
- `import Playgrounds` removed — was an artifact of the initial template
- RoomPlan does NOT need a special entitlement
- Simulator: `RoomCaptureSession.isSupported` returns `false` → shows mock room alert
