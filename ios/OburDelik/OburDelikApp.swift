import SwiftUI
import WebKit
import AVFoundation
import UniformTypeIdentifiers
import StoreKit

/// Recipe Hole: oyunun web dosyaları uygulamanın içinde (web klasörü) durur ve
/// "obur://oyun/" adresinden sunulur; internet bağlantısı gerekmez.
@main
struct OburDelikApp: App {
    init() {
        // Oyunun sesleri sessiz moda uysun, başka uygulamanın müziğini kesmesin.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
    }

    var body: some Scene {
        WindowGroup {
            OyunGorunumu()
                .ignoresSafeArea()
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .background(Color(red: 10 / 255, green: 95 / 255, blue: 104 / 255))
        }
    }
}

struct OyunGorunumu: UIViewRepresentable {
    static let sema = "obur"

    func makeCoordinator() -> Yonetici { Yonetici() }

    func makeUIView(context: Context) -> WKWebView {
        let ayar = WKWebViewConfiguration()
        ayar.setURLSchemeHandler(context.coordinator.dosyalar, forURLScheme: Self.sema)
        ayar.allowsInlineMediaPlayback = true
        ayar.mediaTypesRequiringUserActionForPlayback = []
        ayar.websiteDataStore = .default()
        // Ödüllü reklam açıksa oyun "Reklam izle: +20 saniye" düğmesini gösterir.
        // 5. galibiyetten sonra oyun bir kez "bizi değerlendir" penceresini ister.
        ayar.userContentController.add(context.coordinator, name: "degerlendir")
        ayar.userContentController.add(context.coordinator, name: "titresim")
        ayar.userContentController.add(context.coordinator, name: "bildirim")
        if Reklam.etkin {
            ayar.userContentController.add(context.coordinator, name: "reklam")
            ayar.userContentController.add(context.coordinator, name: "gecis")
        }

        let web = WKWebView(frame: .zero, configuration: ayar)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 10 / 255, green: 95 / 255, blue: 104 / 255, alpha: 1)
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        #if DEBUG
        web.isInspectable = true
        #endif
        context.coordinator.web = web
        web.load(URLRequest(url: URL(string: "\(Self.sema)://oyun/index.html")!))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}

    final class Yonetici: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
        let dosyalar = DosyaSunucu()
        weak var web: WKWebView?

        /// Oyun süre bitince ek süre için reklam ister; sonuç oyuna reklamSonuc(true/false) ile döner.
        func userContentController(_ denetleyici: WKUserContentController, didReceive mesaj: WKScriptMessage) {
            if mesaj.name == "titresim" {
                if let tur = mesaj.body as? String { Titresim.cal(tur) }
                return
            }
            if mesaj.name == "bildirim" {
                if let veri = mesaj.body as? [String: Any] { Bildirim.guncelle(veri) }
                return
            }
            if mesaj.name == "degerlendir" {
                // Apple pencereyi yılda en çok 3 kez gösterir; ne zaman çıkacağına iOS karar verir.
                if let sahne = web?.window?.windowScene { AppStore.requestReview(in: sahne) }
                return
            }
            if mesaj.name == "gecis" {
                web?.setAllMediaPlaybackSuspended(true)
                Reklam.shared.gecisGoster { [weak self] in
                    self?.web?.setAllMediaPlaybackSuspended(false)
                    self?.web?.evaluateJavaScript("gecisSonuc()")
                }
                return
            }
            guard mesaj.name == "reklam" else { return }
            web?.setAllMediaPlaybackSuspended(true)
            Reklam.shared.goster { [weak self] izlendi in
                self?.web?.setAllMediaPlaybackSuspended(false)
                self?.web?.evaluateJavaScript("reklamSonuc(\(izlendi))")
            }
        }

        /// Oyunun dışına giden bağlantılar (model yapımcıları, gizlilik) Safari'de açılır.
        func webView(_ web: WKWebView, decidePolicyFor eylem: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = eylem.request.url, url.scheme == "http" || url.scheme == "https" {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }

        /// target="_blank" bağlantılar için yeni pencere açılmaz, Safari kullanılır.
        func webView(_ web: WKWebView, createWebViewWith ayar: WKWebViewConfiguration,
                     for eylem: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = eylem.request.url { UIApplication.shared.open(url) }
            return nil
        }

        /// Oyun açıldıktan sonra reklam izni sorulur ve ilk reklam hazırlanır.
        func webView(_ web: WKWebView, didFinish gezinme: WKNavigation!) {
            if Reklam.etkin { Reklam.shared.hazirla() }
        }

        /// Web içeriği bellek yüzünden kapanırsa oyunu yeniden yükle.
        func webViewWebContentProcessDidTerminate(_ web: WKWebView) {
            web.reload()
        }
    }
}

/// Uygulama paketindeki web klasörünü obur:// adresinden sunar.
final class DosyaSunucu: NSObject, WKURLSchemeHandler {
    private let kok = Bundle.main.resourceURL!.appendingPathComponent("web", isDirectory: true).standardizedFileURL

    func webView(_ web: WKWebView, start gorev: WKURLSchemeTask) {
        guard let url = gorev.request.url else { return }
        var yol = url.path
        if yol.isEmpty || yol == "/" { yol = "/index.html" }
        let dosya = kok.appendingPathComponent(String(yol.dropFirst())).standardizedFileURL
        guard dosya.path.hasPrefix(kok.path + "/"), let veri = try? Data(contentsOf: dosya) else {
            gorev.didReceive(HTTPURLResponse(url: url, statusCode: 404, httpVersion: "HTTP/1.1", headerFields: nil)!)
            gorev.didFinish()
            return
        }
        let tur = UTType(filenameExtension: dosya.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
        let basliklar = ["Content-Type": tur, "Content-Length": String(veri.count), "Cache-Control": "no-cache"]
        gorev.didReceive(HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: basliklar)!)
        gorev.didReceive(veri)
        gorev.didFinish()
    }

    func webView(_ web: WKWebView, stop gorev: WKURLSchemeTask) {}
}

