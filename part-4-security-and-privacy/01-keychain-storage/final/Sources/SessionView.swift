import SwiftUI

struct SessionView: View {
    let session: SessionModel

    var body: some View {
        NavigationStack {
            List {
                LabeledContent("Status", value: session.isSignedIn ? "Signed in" : "Signed out")

                if session.isSignedIn {
                    Button("Sign Out", role: .destructive) { session.signOut() }
                } else {
                    Button("Sign In") { session.signIn() }
                }

                if let message = session.errorMessage {
                    Text(message).foregroundStyle(.red)
                }
            }
            .navigationTitle("Keychain Storage")
        }
    }
}
