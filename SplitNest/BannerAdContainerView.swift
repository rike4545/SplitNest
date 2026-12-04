import SwiftUI

#if os(iOS) && canImport(GoogleMobileAds)
import GoogleMobileAds

struct BannerAdContainerView: View {
    private var consent = AdConsentGate.shared
    private var removeAds = RemoveAdsStore.shared
    @State private var bannerWidth: CGFloat = 0

    var body: some View {
        // No ad request before consent allows it, and none after Remove Ads.
        if consent.canRequestAds && !removeAds.isAdFree {
            bannerCard
        } else if !removeAds.isAdFree {
            supportRow
        }
    }

    private var bannerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sponsored")
                .font(.caption)
                .foregroundStyle(.secondary)

            // The slot is as tall as the large adaptive banner Google sizes
            // for this width, so the ad is never cut off.
            Color.clear
                .frame(height: bannerWidth > 0 ? largeAnchoredAdaptiveBanner(width: bannerWidth).size.height : 0)
                .frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { bannerWidth = $0 }
                .overlay {
                    if bannerWidth > 0 {
                        BannerAdView(adUnitID: AdMobConfig.bannerAdUnitID, width: bannerWidth)
                            .frame(width: bannerWidth, height: largeAnchoredAdaptiveBanner(width: bannerWidth).size.height)
                    }
                }

            supportRow
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    /// Remove Ads, Restore Purchase and (where Google requires it) Ad Privacy Choices.
    private var supportRow: some View {
        HStack(spacing: 16) {
            Button(removeAds.displayPrice.map { "Remove Ads – \($0)" } ?? "Remove Ads") {
                Task { await removeAds.purchase() }
            }
            .disabled(removeAds.product == nil || removeAds.isPurchasing)
            Button("Restore") {
                Task { await removeAds.restore() }
            }
            .disabled(removeAds.isPurchasing)
            AdPrivacyChoicesButton()
        }
        .font(.caption)
    }
}

private struct BannerAdView: UIViewRepresentable {
    let adUnitID: String
    let width: CGFloat

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView()
        banner.adUnitID = adUnitID
        banner.delegate = context.coordinator
        loadAd(into: banner, width: width)
        context.coordinator.lastLoadedWidth = width
        return banner
    }

    func updateUIView(_ banner: BannerView, context: Context) {
        guard abs(context.coordinator.lastLoadedWidth - width) > 1 else { return }
        loadAd(into: banner, width: width)
        context.coordinator.lastLoadedWidth = width
    }

    private func loadAd(into banner: BannerView, width: CGFloat) {
        let adSize = largeAnchoredAdaptiveBanner(width: width)
        banner.adSize = adSize
        banner.load(Request())
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        var lastLoadedWidth: CGFloat = 0
    }
}
#else
struct BannerAdContainerView: View {
    var body: some View {
        EmptyView()
    }
}
#endif
