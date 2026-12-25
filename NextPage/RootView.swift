import SwiftUI
import NextPageCore

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if model.hasOpenDocument {
                ViewerView()
            } else {
                LibraryView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: model.hasOpenDocument)
        .sheet(isPresented: $model.showSettings) {
            SettingsView()
                .environmentObject(model)
        }
        .alert("导入失败", isPresented: Binding(
            get: { model.importError != nil },
            set: { if !$0 { model.importError = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(model.importError ?? "")
        }
    }
}
