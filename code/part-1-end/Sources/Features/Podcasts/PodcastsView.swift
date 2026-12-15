import SwiftUI

/// The podcasts screen. Renders its view model's one `state` and reports what the user does:
/// searching, retrying, choosing a show.
struct PodcastsView: View {
    @Bindable var viewModel: PodcastsViewModel
    /// The user chose a show; here is its page on Apple Podcasts.
    var onOpen: (URL) -> Void = { _ in }

    var body: some View {
        content
            .navigationTitle("Podcasts")
            .searchable(text: $viewModel.query, prompt: "Shows, hosts, topics")
            .onSubmit(of: .search) {
                Task { await viewModel.search() }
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
                    if let url = row.link { onOpen(url) }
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

#Preview("Idle") { NavigationStack { PodcastsView(viewModel: .preview(.idle)) } }
#Preview("Loading") { NavigationStack { PodcastsView(viewModel: .preview(.loading)) } }
#Preview("Loaded") { NavigationStack { PodcastsView(viewModel: .preview(.loaded([.songExploder, .keywordStuffed, .bare]))) } }
#Preview("Empty") { NavigationStack { PodcastsView(viewModel: .preview(.empty(term: "zzzzqqq"))) } }
#Preview("Failed") {
    NavigationStack { PodcastsView(viewModel: .preview(.failed(message: SearchError.offline.localizedDescription))) }
}

private extension PodcastsViewModel {
    /// A view model parked in `state`. Its client is real but never called unless you search.
    static func preview(_ state: ViewState) -> PodcastsViewModel {
        let logger = OSLogLogger(category: "preview")
        return PodcastsViewModel(client: MedleyApp.makeSearchClient(flags: LocalFeatureFlags()), logger: logger,
                                 analytics: ConsoleAnalyticsTracker(logger: logger), locale: .current, state: state)
    }
}
