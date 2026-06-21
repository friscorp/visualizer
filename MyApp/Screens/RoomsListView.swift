import SwiftUI
import RoomPlan

struct RoomsListView: View {
    @Environment(RoomStore.self) private var store
    @State private var showingScanner = false
    @State private var showingUnsupportedAlert = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.rooms) { room in
                    NavigationLink(value: room.id) {
                        RoomRow(room: room)
                    }
                }
                .onDelete { offsets in
                    offsets.map { store.rooms[$0] }.forEach { store.delete(room: $0) }
                }
            }
            .navigationTitle("Rooms")
            .navigationDestination(for: UUID.self) { id in
                RoomSummaryView(roomID: id)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Scan Room", systemImage: "camera.viewfinder") {
                        if RoomCaptureSession.isSupported {
                            showingScanner = true
                        } else {
                            showingUnsupportedAlert = true
                        }
                    }
                }
            }
            .sheet(isPresented: $showingScanner) {
                RoomScanView { capturedRoom in
                    store.add(room: capturedRoom)
                    showingScanner = false
                }
                .ignoresSafeArea()
            }
            .alert("LiDAR Not Available", isPresented: $showingUnsupportedAlert) {
                Button("Add Mock Room") {
                    store.add(room: .mock())
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("RoomPlan requires a LiDAR-equipped iPhone (12 Pro or newer). A pre-built mock room will be added for testing.")
            }
            .overlay {
                if store.rooms.isEmpty {
                    ContentUnavailableView(
                        "No Rooms Yet",
                        systemImage: "house.circle",
                        description: Text("Tap \"Scan Room\" to capture your space.")
                    )
                }
            }
        }
    }
}

private struct RoomRow: View {
    let room: Room

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(room.name)
                .font(.headline)
            Text(String(format: "%.0f\" × %.0f\" × %.0f\" H",
                        room.dimensions.widthInches,
                        room.dimensions.depthInches,
                        room.dimensions.heightInches))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
