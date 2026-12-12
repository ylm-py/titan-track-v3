import SwiftUI

@main
struct TitanTrackApp: App {
    @State private var services = AppServices.make()

    var body: some Scene {
        WindowGroup {
            if let services {
                RootView()
                    .environment(services.auth)
                    .environment(services.store)
                    .environment(services.catalog)
                    .environment(services.workout)
                    .environment(services.navigator)
                    .environment(\.appServices, services)
            } else {
                MissingConfigurationView()
            }
        }
    }
}
