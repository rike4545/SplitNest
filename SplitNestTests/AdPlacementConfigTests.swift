import Foundation
import Testing
@testable import SplitNest

/// Guards the ad setup: debug and test builds must only ever request Google's
/// sample units (live impressions from development break AdMob policy), live
/// units must belong to this publisher account, and the app ID in Info.plist
/// must match the one the code starts the SDK with.
@MainActor
struct AdPlacementConfigTests {
    private let googleTestUnit = "ca-app-pub-3940256099942544/"
    private let publisherUnit = "ca-app-pub-9917450718827221/"
    private let publisherApp = "ca-app-pub-9917450718827221~"

    private func infoPlistAppID() -> String? {
        Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") as? String
    }

    @Test func debugBuildsUseGoogleTestBanner() {
        #expect(AdMobConfig.bannerAdUnitID == AdMobConfig.testBannerAdUnitID)
        #expect(AdMobConfig.testBannerAdUnitID.hasPrefix(googleTestUnit))
    }

    @Test func liveBannerBelongsToPublisher() {
        #expect(AdMobConfig.liveBannerAdUnitID.hasPrefix(publisherUnit))
    }

    @Test func infoPlistAppIDMatchesCode() {
        #expect(AdMobConfig.appID.hasPrefix(publisherApp))
        #expect(infoPlistAppID() == AdMobConfig.appID)
    }
}
