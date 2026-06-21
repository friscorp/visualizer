import SwiftUI

@main struct MyApp: App {
    @State private var store = RoomStore()

    var body: some Scene {
        WindowGroup {
            RoomsListView()
                .environment(store)
        }
    }
}
