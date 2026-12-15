import UIKit
import AppTrackingTransparency
import GoogleMobileAds
import UserMessagingPlatform

/// Süre bitince "+20 saniye" için Google AdMob ödüllü reklamı.
///
/// Şu an Google'ın TEST kimlikleri kullanılıyor. Mağazaya göndermeden önce
/// AdMob hesabındaki kendi kimliklerini yaz:
/// - `odulluReklam`: AdMob'daki ödüllü reklam biriminin kimliği (ca-app-pub-…/…)
/// - Info.plist içindeki `GADApplicationIdentifier`: uygulama kimliği (ca-app-pub-…~…)
@MainActor
final class Reklam: NSObject, FullScreenContentDelegate {
    static let etkin = true
    static let shared = Reklam()

    // Gerçek kimlikler yalnızca App Store derlemesinde (MAGAZA bayrağı) kullanılır;
    // telefona test için kurulan derlemeler Google test reklamı gösterir.
    #if MAGAZA
    private let odulluReklam = "ca-app-pub-5651968244627563/9066317590"
    private let gecisReklam = "ca-app-pub-5651968244627563/1183958145"
    #else
    private let odulluReklam = "ca-app-pub-3940256099942544/1712485313" // TEST
    private let gecisReklam = "ca-app-pub-3940256099942544/4411468910" // TEST
    #endif

    private var gecis: InterstitialAd?
    private var gecisYukleniyor = false
    private var gecisBitti: (() -> Void)?

    private var reklam: RewardedAd?
    private var yukleniyor = false
    private var basladi = false
    private var odulKazanildi = false
    private var bitti: ((Bool) -> Void)?

    /// Önce Avrupa gizlilik onayı (gerekiyorsa), sonra iPhone'un izleme izni, sonra reklam yüklenir.
    func hazirla() {
        guard !basladi else { return }
        basladi = true
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { _ in
            Task { @MainActor in
                guard let ekran = Self.ustEkran() else { return self.izlemeIzni() }
                ConsentForm.loadAndPresentIfRequired(from: ekran) { _ in
                    Task { @MainActor in self.izlemeIzni() }
                }
            }
        }
    }

    private func izlemeIzni() {
        guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return baslat() }
        ATTrackingManager.requestTrackingAuthorization { _ in
            Task { @MainActor in self.baslat() }
        }
    }

    private func baslat() {
        guard ConsentInformation.shared.canRequestAds else { return }
        MobileAds.shared.start { _ in
            Task { @MainActor in self.yukle(); self.gecisYukle() }
        }
    }

    private func gecisYukle() {
        guard gecis == nil, !gecisYukleniyor, ConsentInformation.shared.canRequestAds else { return }
        gecisYukleniyor = true
        InterstitialAd.load(with: gecisReklam, request: Request()) { yeni, _ in
            Task { @MainActor in
                self.gecisYukleniyor = false
                self.gecis = yeni
                self.gecis?.fullScreenContentDelegate = self
            }
        }
    }

    /// Bölüm sonu geçiş reklamı; hazır değilse hemen devam eder.
    func gecisGoster(_ devam: @escaping () -> Void) {
        guard let gecis, let ekran = Self.ustEkran() else {
            devam()
            if basladi { gecisYukle() }
            return
        }
        gecisBitti = devam
        gecis.present(from: ekran)
    }

    private func yukle() {
        guard reklam == nil, !yukleniyor, ConsentInformation.shared.canRequestAds else { return }
        yukleniyor = true
        RewardedAd.load(with: odulluReklam, request: Request()) { yeni, _ in
            Task { @MainActor in
                self.yukleniyor = false
                self.reklam = yeni
                self.reklam?.fullScreenContentDelegate = self
            }
        }
    }

    /// Reklamı oynatır; sonuna kadar izlenip kapatılınca true döner.
    func goster(_ sonuc: @escaping (Bool) -> Void) {
        guard let reklam, let ekran = Self.ustEkran() else {
            sonuc(false)
            if basladi { yukle() } else { hazirla() }
            return
        }
        odulKazanildi = false
        bitti = sonuc
        reklam.present(from: ekran) { [weak self] in
            self?.odulKazanildi = true
        }
    }

    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        let gecisMi = ad is InterstitialAd
        Task { @MainActor in gecisMi ? self.gecisKapandi() : self.kapandi(self.odulKazanildi) }
    }

    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        let gecisMi = ad is InterstitialAd
        Task { @MainActor in gecisMi ? self.gecisKapandi() : self.kapandi(false) }
    }

    private func gecisKapandi() {
        gecis = nil
        let f = gecisBitti
        gecisBitti = nil
        f?()
        gecisYukle()
    }

    private func kapandi(_ izlendi: Bool) {
        reklam = nil
        let f = bitti
        bitti = nil
        f?(izlendi)
        yukle()
    }

    private static func ustEkran() -> UIViewController? {
        let sahne = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        var ekran = sahne?.windows.first(where: \.isKeyWindow)?.rootViewController
        while let ust = ekran?.presentedViewController { ekran = ust }
        return ekran
    }
}
