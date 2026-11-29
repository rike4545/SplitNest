// SplitNestApp.swift

import SwiftUI
#if os(iOS)
import GoogleMobileAds
#endif

@main
struct SplitNestApp: App {
    @StateObject private var householdStore = HouseholdStore()
    @StateObject private var assistantStore = AiAssistantStore(service: MockAiAssistantService())

    init() {
        FirebaseBootstrap.configureIfAvailable()
#if os(iOS)
        let configuration = MobileAds.shared.requestConfiguration
        configuration.setPublisherFirstPartyIDEnabled(false)
        configuration.publisherPrivacyPersonalizationState = .disabled
        // Mobile Ads starts in AdConsentGate, after Google's consent form.
#endif
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(householdStore)
                .environmentObject(assistantStore)
#if os(iOS)
                .removeAdsSupportPrompts()
                .task {
                    await RemoveAdsStore.shared.load()
                    await AdConsentGate.shared.gatherConsentAndStartAds(
                        skipAds: RemoveAdsStore.shared.isAdFree
                    )
                }
#endif
        }
    }
}
