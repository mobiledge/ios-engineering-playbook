import Foundation
import Testing
@testable import Medley

/// `DeepLink(url:)`: what the app accepts from outside, and everything it refuses.
struct DeepLinkTests {
    @Test func aTrackLinkParsesItsID() {
        #expect(DeepLink(url: URL(string: "medley://track/1097861834")!) == .track(id: 1_097_861_834))
    }

    @Test(arguments: [
        "https://medley.app/track/1",   // wrong scheme
        "medley://album/1",             // unknown host
        "medley://track/",              // no ID
        "medley://track/abc",           // not a number
        "medley://track/-4",            // not a catalog ID
        "medley://track/1/2",           // extra path
    ])
    func anythingElseIsRejected(link: String) {
        #expect(DeepLink(url: URL(string: link)!) == nil)
    }
}
