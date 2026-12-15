import SwiftUI

struct VaultView: View {
    @Bindable var viewModel: VaultViewModel

    var body: some View {
        NavigationStack {
            List {
                accountSection

                if let session = viewModel.activeSession {
                    sessionDetailsSection(session)
                    vaultItemsSection
                }

                storageInspectorSection
            }
            .navigationTitle("KeychainLab (Starter)")
        }
    }

    private var accountSection: some View {
        Section("1. Switch Accounts (Shared Device)") {
            ForEach(AccountProfile.demoAccounts) { account in
                HStack {
                    VStack(alignment: .leading) {
                        Text(account.displayName)
                            .font(.headline)
                        Text(account.email)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if viewModel.activeSession?.accountID == account.id {
                        Button("Sign Out", role: .destructive) {
                            viewModel.signOut()
                        }
                        .buttonStyle(.bordered)
                    } else {
                        Button("Sign In") {
                            viewModel.signIn(as: account)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }

            if let status = viewModel.statusMessage {
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func sessionDetailsSection(_ session: Session) -> some View {
        Section("2. Active Session (Unguarded)") {
            LabeledContent("Account ID", value: session.accountID)
            LabeledContent("Refresh Token", value: session.refreshToken)
                .font(.caption.monospaced())

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recovery Secret")
                        .font(.subheadline)
                    Text(viewModel.isRecoverySecretRevealed ? session.recoverySecret : "••••-••••-••••-••••")
                        .font(.caption.monospaced())
                        .foregroundStyle(viewModel.isRecoverySecretRevealed ? .red : .secondary)
                }
                Spacer()
                Button(viewModel.isRecoverySecretRevealed ? "Hide" : "Reveal") {
                    viewModel.toggleRecoverySecret()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var vaultItemsSection: some View {
        Section("3. Private Vault Items") {
            HStack {
                TextField("e.g. Alice's Tax PIN", text: $viewModel.newItemTitle)
                    .textFieldStyle(.roundedBorder)
                Button("Add") {
                    viewModel.addItem()
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.newItemTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if viewModel.items.isEmpty {
                Text("No saved items yet.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.items) { item in
                    Text(item.title)
                }
            }
        }
    }

    private var storageInspectorSection: some View {
        Section("4. UserDefaults Plaintext Inspector (THREAT T1)") {
            Text(viewModel.plaintextDefaultsExposure)
                .font(.caption2.monospaced())
                .foregroundStyle(.orange)
                .textSelection(.enabled)
        }
    }
}
