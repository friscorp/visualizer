import SwiftUI

struct RoomSummaryView: View {
    @Environment(RoomStore.self) private var store
    let roomID: UUID
    @State private var showingRenameAlert = false
    @State private var pendingName = ""

    private var room: Room? { store.rooms.first { $0.id == roomID } }

    var body: some View {
        Group {
            if let room {
                content(room: room)
            } else {
                ContentUnavailableView("Room not found", systemImage: "questionmark.square")
            }
        }
        .navigationBarTitleDisplayMode(.large)
    }

    @ViewBuilder
    private func content(room: Room) -> some View {
        List {
            Section("Dimensions") {
                dimRow("Width",  inches: room.dimensions.widthInches)
                dimRow("Depth",  inches: room.dimensions.depthInches)
                dimRow("Height", inches: room.dimensions.heightInches)
            }

            let doors    = room.features.filter { $0.kind == .door }
            let windows  = room.features.filter { $0.kind == .window }
            let openings = room.features.filter { $0.kind == .opening }
            let walls    = room.features.filter { $0.kind == .wall }

            if !doors.isEmpty || !windows.isEmpty || !openings.isEmpty {
                Section("Openings") {
                    ForEach(windows)  { featureRow($0) }
                    ForEach(doors)    { featureRow($0) }
                    ForEach(openings) { featureRow($0) }
                }
            }

            if !walls.isEmpty {
                Section("Walls (\(walls.count))") {
                    ForEach(walls.prefix(8)) { featureRow($0) }
                    if walls.count > 8 {
                        Text("+ \(walls.count - 8) more…")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
            }

            if !room.constraints.isEmpty {
                Section("Constraints") {
                    ForEach(room.constraints, id: \.self) { Text($0) }
                }
            }

            let layouts = store.layouts(for: room.id)
            Section("Layouts (\(layouts.count))") {
                ForEach(layouts) { layout in
                    NavigationLink(layout.name) {
                        // TODO Phase 4: LayoutEditorView(layoutID: layout.id)
                        Text("2D layout editor coming in Phase 4")
                            .foregroundStyle(.secondary)
                            .navigationTitle(layout.name)
                    }
                }
                Button("New Layout") {
                    store.add(layout: .empty(
                        name: "Layout \(layouts.count + 1)",
                        roomID: room.id
                    ))
                }
            }

            Section {
                LabeledContent("Scanned",
                               value: room.scanDate.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .navigationTitle(room.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Rename") {
                    pendingName = room.name
                    showingRenameAlert = true
                }
            }
        }
        .alert("Room Name", isPresented: $showingRenameAlert) {
            TextField("Name", text: $pendingName)
            Button("Save") {
                if var updated = self.room {
                    updated.name = pendingName
                    store.update(room: updated)
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func dimRow(_ label: String, inches: Double) -> some View {
        LabeledContent(label) {
            Text(String(format: "%.0f\" (%.1f ft)", inches, inches / 12))
        }
    }

    @ViewBuilder
    private func featureRow(_ feature: RoomFeature) -> some View {
        HStack {
            Image(systemName: featureIcon(feature.kind))
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(feature.kind.rawValue.capitalized)
            Spacer()
            Text(String(format: "%.0f\" × %.0f\"",
                        feature.widthInches, feature.heightInches))
                .foregroundStyle(.secondary)
                .font(.caption)
        }
    }

    private func featureIcon(_ kind: FeatureKind) -> String {
        switch kind {
        case .wall:    return "rectangle"
        case .door:    return "door.left.hand.open"
        case .window:  return "rectangle.split.2x1"
        case .opening: return "arrow.left.and.right"
        }
    }
}
