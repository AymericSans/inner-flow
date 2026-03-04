import SwiftUI

extension View {
    func appearanceToolbar() -> some View {
        modifier(AppearanceToolbarModifier())
    }
}

private struct AppearanceToolbarModifier: ViewModifier {
    @AppStorage("appearanceMode") private var appearanceMode = "system"

    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Appearance", selection: $appearanceMode) {
                        Label("System", systemImage: "circle.lefthalf.filled").tag("system")
                        Label("Light", systemImage: "sun.max").tag("light")
                        Label("Dark", systemImage: "moon").tag("dark")
                    }
                } label: {
                    Image(systemName: appearanceIcon)
                }
            }
        }
    }

    private var appearanceIcon: String {
        switch appearanceMode {
        case "light": "sun.max"
        case "dark": "moon"
        default: "circle.lefthalf.filled"
        }
    }
}
