import SwiftUI
import WebKit

/// Oyunun bordo zemini. Sayfa açılana kadar ekranda bu renk görünür.
private let zemin = UIColor(red: 0.149, green: 0.031, blue: 0.071, alpha: 1)

@main
struct BilardoApp: App {
    var body: some Scene {
        WindowGroup {
            OyunEkrani()
                .ignoresSafeArea()
                .background(Color(uiColor: zemin).ignoresSafeArea())
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .defersSystemGestures(on: .all) // ıstakayı çekerken uygulama yanlışlıkla kapanmasın
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true } // ara sahnede ekran kararmasın
        }
    }
}

/// Uygulamanın içindeki index.html dosyasını gösterir. İnternete hiç bağlanmaz.
struct OyunEkrani: UIViewRepresentable {
    func makeCoordinator() -> Kayit { Kayit() }

    func makeUIView(context: Context) -> WKWebView {
        let ayar = WKWebViewConfiguration()
        ayar.allowsInlineMediaPlayback = true
        ayar.mediaTypesRequiringUserActionForPlayback = []
        ayar.userContentController.add(context.coordinator, name: Kayit.kanal)
        ayar.userContentController.addUserScript(context.coordinator.betik())

        let gorunum = WKWebView(frame: .zero, configuration: ayar)
        gorunum.navigationDelegate = context.coordinator
        gorunum.isOpaque = false
        gorunum.backgroundColor = zemin
        gorunum.allowsLinkPreview = false
        gorunum.scrollView.backgroundColor = zemin
        gorunum.scrollView.isScrollEnabled = false
        gorunum.scrollView.contentInsetAdjustmentBehavior = .never

        if let sayfa = Bundle.main.url(forResource: "index", withExtension: "html") {
            gorunum.loadFileURL(sayfa, allowingReadAccessTo: sayfa.deletingLastPathComponent())
        }
        return gorunum
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

/// Oyun kaydını telefonda tutar: sayfa kaydettikçe buraya yazılır, uygulama açılınca sayfaya geri verilir.
final class Kayit: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
    static let kanal = "kayit"
    private let anahtar = "bilardo8.v1"

    func betik() -> WKUserScript {
        let kayitli = UserDefaults.standard.string(forKey: anahtar) ?? ""
        var veri = "[\"\"]"
        if let kod = try? JSONEncoder().encode([kayitli]), let yazi = String(data: kod, encoding: .utf8) { veri = yazi }
        let js = """
        (() => {
          const anahtar = "\(anahtar)";
          let veri = \(veri)[0] || null;
          const depo = Storage.prototype, oku = depo.getItem, yaz = depo.setItem;
          depo.getItem = function (a) { return a === anahtar ? veri : oku.call(this, a); };
          depo.setItem = function (a, b) {
            if (a !== anahtar) return yaz.call(this, a, b);
            veri = String(b);
            window.webkit.messageHandlers.\(Kayit.kanal).postMessage(veri);
          };
        })();
        """
        return WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if let yazi = message.body as? String { UserDefaults.standard.set(yazi, forKey: anahtar) }
    }

    /// Telefon arka planda sayfayı kapatırsa oyunu son kayıttan yeniden açar.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        let denetci = webView.configuration.userContentController
        denetci.removeAllUserScripts()
        denetci.addUserScript(betik())
        webView.reload()
    }
}
