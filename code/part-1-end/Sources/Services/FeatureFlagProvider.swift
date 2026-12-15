/// A behaviour that can be switched without changing the code that uses it.
enum FeatureFlag: String, CaseIterable, Sendable {
    /// Show tracks Apple marks explicit in search results.
    case explicitResults

    /// The value used when nothing overrides it.
    var defaultValue: Bool {
        switch self {
        case .explicitResults: false
        }
    }
}

/// Answers whether a flag is on. Callers ask this, never read a literal or a global.
protocol FeatureFlagProvider: Sendable {
    func isEnabled(_ flag: FeatureFlag) -> Bool
}

/// Flags decided at build time: each flag's default, unless an override says otherwise.
struct LocalFeatureFlags: FeatureFlagProvider {
    private let overrides: [FeatureFlag: Bool]

    init(overrides: [FeatureFlag: Bool] = [:]) {
        self.overrides = overrides
    }

    func isEnabled(_ flag: FeatureFlag) -> Bool {
        overrides[flag] ?? flag.defaultValue
    }
}
