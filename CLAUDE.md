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

- ## Core
- I want to make an app to help me design my office. it should be on iphone and utilize the sensors and use of mesauremnt that the measure app uses so that i can just do a 360 in a room and it understands the dimensions and feel (though i can also add the actual dimensions to help it visualize. and then the ai infers things like windows and closet doors based on what i mention. and then its able to pull from sources i want like pottery barn, west elm, others etc. and then it should link to other AIs via mcp so in a chat like this if i'm talking about something it can send to the app so i can visualize it and vice versa where i can send something i like that i see in the app and talk about it. and i should be able to add my own reference photos that it looks at very loosely, and i should be able to easily look at things through a 3d visualizer from my computer to show off and then it should save different layouts i can look through, and use AR to keep it in the same place when i load it up each time. does this make sense? am i missing anything?
