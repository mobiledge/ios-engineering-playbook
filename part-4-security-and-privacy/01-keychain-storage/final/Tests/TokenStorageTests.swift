import Foundation
import Testing
@testable import KeychainStorage

/// These tests run against the store the app really uses, so `starter/` and `final/` share this file.
@MainActor
@Suite(.serialized)
struct TokenStorageTests {
    private let token = SessionModel.demoToken
    private let store = KeychainStorageApp.makeTokenStore()

    init() throws {
        try store.delete()
    }

    @Test("The preferences scan finds a secret saved as text or as data")
    func scanFindsPlantedSecret() throws {
        let defaults = UserDefaults.standard
        defer { defaults.removeObject(forKey: "planted") }

        defaults.set("planted_text", forKey: "planted")
        #expect(try preferencesContain("planted_text"))

        defaults.set(Data(#"{"token":"planted_data"}"#.utf8), forKey: "planted")
        #expect(try preferencesContain("planted_data"))
    }

    @Test("Signing in keeps the token out of UserDefaults")
    func tokenStaysOutOfPreferences() throws {
        SessionModel(store: store).signIn()

        #expect(try store.load() == token)
        #expect(try !preferencesContain(token))
    }

    @Test("The user is still signed in after a relaunch")
    func sessionSurvivesRelaunch() {
        SessionModel(store: store).signIn()

        #expect(SessionModel(store: KeychainStorageApp.makeTokenStore()).isSignedIn)
    }

    @Test("Saving a new token replaces the old one")
    func savingReplacesToken() throws {
        try store.save("rt_old")
        try store.save("rt_new")

        #expect(try store.load() == "rt_new")
    }

    @Test("Signing out deletes the token")
    func signOutDeletesToken() throws {
        let session = SessionModel(store: store)
        session.signIn()
        session.signOut()

        #expect(try store.load() == nil)
    }

    /// Searches the bytes of the app's preferences. Printing the dictionary would hide secrets
    /// stored as `Data`, which prints as shortened hex.
    private func preferencesContain(_ secret: String) throws -> Bool {
        let bundleID = try #require(Bundle.main.bundleIdentifier)
        let preferences = UserDefaults.standard.persistentDomain(forName: bundleID) ?? [:]
        let bytes = try PropertyListSerialization.data(fromPropertyList: preferences, format: .binary, options: 0)
        return bytes.range(of: Data(secret.utf8)) != nil
    }
}
