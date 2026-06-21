# OfficeDesigner — MVP Plan

## Goal
Smallest useful "Office Digital Twin": scan a room → save → view/edit dimensions → place furniture rectangles → save named layouts.

One room, one product, one layout, one AR view — proves the whole product.

---

## Phase 1 — Room Scan & Save ✅ (complete)

**Deliverable**: User can scan a room with iPhone, see dimensions + features, and save it.

- [x] SwiftUI app shell (`@main MyApp: App`) with `RoomStore` in environment
- [x] `RoomsListView` — list of rooms, Scan button, LiDAR-unavailable fallback
- [x] `RoomScanView` — `UIViewControllerRepresentable` wrapping `RoomCaptureView`
  - `RoomCaptureViewDelegate` returns `false` from `shouldPresent` (we process manually)
  - `RoomCaptureSessionDelegate` + `RoomBuilder` → `CapturedRoom`
  - Converts to `Room` model: bounding box from wall endpoints, features from doors/windows
- [x] `RoomSummaryView` — dimensions, feature list, constraint list, layouts stub
- [x] `RoomStore` — `@Observable`, JSON persistence in Documents directory
- [x] Data models: `Room`, `Product`, `Layout`, `Placement` (all Codable)
- [x] Mock room for Simulator testing (13 ft × 11 ft, window + door + closet)

**Key data**:
- Room 13 ft × 11 ft × 8 ft ceiling = 3.9624 × 3.3528 × 2.4384 m
- Existing desk: 53" × 29" = 1.3462 × 0.7366 m

---

## Phase 2 — Manual Correction

**Goal**: Edit room dimensions and feature positions after scanning.

Tasks:
- [ ] `ManualCorrectionView` — form with width/depth/height fields (in inches)
- [ ] Feature editor — add/edit/delete windows, doors, openings with position
- [ ] Constraint editor — add free-text constraints
- [ ] Pre-populate desk as manual `Product` (53" × 29" × 29")
- [ ] Wire "Edit" button in `RoomSummaryView` to correction screen

---

## Phase 3 — Product URL Import

**Goal**: Paste a furniture product URL → AI extracts dimensions → save to catalog.

Tasks:
- [ ] `ProductImportView` — URL text field + "Import" button
- [ ] Backend endpoint `POST /products/import` (FastAPI or Next.js)
  - Fetch page HTML
  - Claude API: extract name, dimensions (W/D/H), price, images, retailer
  - Return JSON with `dimensionConfidence`, `sourceNotes`, `missingFields`
- [ ] `ProductConfirmView` — review/edit before saving; warn if confidence < 0.8
- [ ] `ProductCatalogView` — list of saved products with dimensions

**Critical**: Dimensions must be treated as verified/critical fields. Style and price can be fuzzy, but W/D/H errors break layout math.

---

## Phase 4 — 2D Layout Editor

**Goal**: Top-down room plan with draggable, rotatable furniture rectangles.

Tasks:
- [ ] `LayoutEditorView` — `Canvas` or `GeometryReader` showing room to scale
- [ ] Draw room outline; mark walls, windows (dashed), doors (arc)
- [ ] Draw product rectangles scaled to room canvas
- [ ] `DragGesture` to reposition products
- [ ] Rotation step buttons (90° increments for MVP)
- [ ] Overlap/collision highlight (red tint)
- [ ] Save named layouts; switch between them
- [ ] "Add product" sheet showing `ProductCatalogView`

---

## Phase 5 — AR View

**Goal**: See saved layout as labeled 3D boxes in the real room.

Tasks:
- [ ] `ARLayoutView` — `ARViewRepresentable` (ARKit + RealityKit)
- [ ] Load `Layout.placements`, create `ModelEntity` boxes per placement
- [ ] Box dimensions from `Product.dimensions`, label from `Product.name`
- [ ] ARWorldTracking for persistent placement

---

## Phase 6 — Desktop 3D Viewer

**Goal**: Render room + layout in a web browser using Three.js.

Tasks:
- [ ] iOS: "Export JSON" action that produces room + layout JSON
- [ ] Next.js app with React Three Fiber
- [ ] Orbit controls, toggle between saved layouts, shopping list sidebar

---

## Phase 7 — MCP Server

Once rooms/layouts/products exist as real data, expose as MCP tools:
- `create_room`, `import_product_from_url`, `create_layout`, `add_product_to_layout`, `compare_layouts`

---

## Data model summary

```
Room
  id: UUID
  name: String
  dimensions: Dimensions (widthMeters, depthMeters, heightMeters)
  features: [RoomFeature] (walls, doors, windows, openings)
  constraints: [String]

Product
  id: UUID
  name, retailer, sourceURL, priceUSD
  dimensions: ProductDimensions (W/D/H in meters, optional depthOpen)
  dimensionConfidence: Double (0–1)
  sourceNotes: [String]
  isManuallyEntered: Bool

Layout
  id: UUID
  name: String
  roomID: UUID
  placements: [Placement]

Placement
  id: UUID
  productID: UUID
  xMeters, zMeters: Double  (from room origin)
  rotationDegrees: Double
```
