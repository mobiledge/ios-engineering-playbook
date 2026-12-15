import SwiftUI

/// The Settings sheet: the app's version and clearing the Library. Values in, intents out.
struct SettingsView: View {
    let version: String
    var onClearLibrary: () -> Void = {}
    var onDone: () -> Void = {}

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Version", value: version)
                }
                Section {
                    Button("Clear Library", role: .destructive) { onClearLibrary() }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { onDone() }
                }
            }
        }
    }
}

#Preview { SettingsView(version: "1.0 (1)") }
