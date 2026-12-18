import Foundation
import Testing
@testable import Medley

/// `AppCoordinator`: where the app goes after each thing a user does.
@MainActor
struct AppCoordinatorTests {
    @Test func choosingASongPushesItsDetailOnTheCurrentTab() {
        let coordinator = AppCoordinator(client: FakeSearchClient(), logger: SpyLogger())

        coordinator.showDetail(for: .letDown, in: .library)

        #expect(coordinator.libraryPath == [.trackDetail(.letDown)])
        #expect(coordinator.musicPath.isEmpty)
    }

    @Test func aTrackDeepLinkOpensItsDetailInMusicOnAFreshStack() async {
        let client = FakeSearchClient()
        client.lookupResult = .success(.letDown)
        let coordinator = AppCoordinator(client: client, logger: SpyLogger())
        coordinator.selectedTab = .library
        coordinator.musicPath = [.trackDetail(.letDown), .trackDetail(.letDown)]
        coordinator.presentSettings()

        await coordinator.handle(URL(string: "medley://track/1097861834")!)

        #expect(client.lookedUpIDs == [1_097_861_834])
        #expect(coordinator.selectedTab == .music)
        #expect(coordinator.musicPath == [.trackDetail(.letDown)])
        #expect(coordinator.sheet == nil)
    }

    @Test func anUnknownLinkIsIgnoredAndLogged() async {
        let logger = SpyLogger()
        let client = FakeSearchClient()
        let coordinator = AppCoordinator(client: client, logger: logger)

        await coordinator.handle(URL(string: "medley://album/1")!)

        #expect(client.lookedUpIDs.isEmpty)
        #expect(coordinator.musicPath.isEmpty)
        #expect(logger.messages.contains { $0.contains("ignored unknown deep link") })
    }

    @Test func aSongTheCatalogDoesNotHaveLeavesTheAppWhereItWas() async {
        let client = FakeSearchClient()
        client.lookupResult = .failure(.notFound)
        let coordinator = AppCoordinator(client: client, logger: SpyLogger())
        coordinator.selectedTab = .podcasts

        await coordinator.handle(URL(string: "medley://track/42")!)

        #expect(coordinator.selectedTab == .podcasts)
        #expect(coordinator.musicPath.isEmpty)
    }

    @Test func settingsIsASheetThatCanBeDismissed() {
        let coordinator = AppCoordinator(client: FakeSearchClient(), logger: SpyLogger())

        coordinator.presentSettings()
        #expect(coordinator.sheet == .settings)

        coordinator.dismissSheet()
        #expect(coordinator.sheet == nil)
    }
}
