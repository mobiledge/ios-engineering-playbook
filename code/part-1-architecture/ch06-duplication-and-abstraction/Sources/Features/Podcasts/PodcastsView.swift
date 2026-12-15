import SwiftUI

/// The podcasts screen. Renders its view model's one `state` and forwards what the
/// user does — searching, retrying, tapping a show. Each result is drawn by `PodcastRow`.
struct PodcastsView: View {
    @Bindable var viewModel: PodcastsViewModel

    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Podcasts")
                .searchable(text: $viewModel.query, prompt: "Shows, hosts, topics")
                .onSubmit(of: .search) {
                    Task { await viewModel.search() }
                }
        }
    }

    @ViewBuilder private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView("Search for a Podcast", systemImage: "mic",
                                   description: Text("Try a show, a host, or a topic."))
        case .loading:
            ProgressView()
        case .loaded(let rows):
            List(rows) { row in
                Button {
                    if let url = row.link {
                        print("opening \(url)")
                        openURL(url)
                    }
                } label: {
                    PodcastRow(row: row)
                }
                .tint(.primary)
            }
        case .empty(let term):
            ContentUnavailableView.search(text: term)
        case .failed(let message):
            ContentUnavailableView {
                Label("Something Went Wrong", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") {
                    Task { await viewModel.search() }
                }
            }
        }
    }
}

// MARK: - Previews: every state, no network

#Preview("Idle") {
    PodcastsView(viewModel: .preview(.idle))
}

#Preview("Loading") {
    PodcastsView(viewModel: .preview(.loading))
}

#Preview("Loaded") {
    PodcastsView(viewModel: .preview(.loaded([.songExploder, .keywordStuffed, .bare])))
}

#Preview("Empty") {
    PodcastsView(viewModel: .preview(.empty(term: "zzzzqqq")))
}

#Preview("Failed") {
    PodcastsView(viewModel: .preview(.failed(message: SearchError.offline.localizedDescription)))
}

private extension PodcastsViewModel {
    /// A view model parked in `state`. Its client is real but never called unless you search.
    static func preview(_ state: ViewState) -> PodcastsViewModel {
        PodcastsViewModel(client: MedleyApp.makeSearchClient(), state: state)
    }
}
