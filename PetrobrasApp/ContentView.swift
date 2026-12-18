import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        EstudosWebView()
            .ignoresSafeArea()
            .background(Color(red: 82 / 255, green: 63 / 255, blue: 119 / 255))
    }
}

/// Guarda o progresso num arquivo dentro do app, além do armazenamento da página.
enum Armazenamento {
    static let chave = "petro27"

    static var arquivo: URL {
        let pasta = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
        return pasta.appendingPathComponent("progresso.json")
    }

    static func carregar() -> String? {
        try? String(contentsOf: arquivo, encoding: .utf8)
    }

    static func salvar(_ texto: String) {
        try? texto.write(to: arquivo, atomically: true, encoding: .utf8)
    }
}

struct EstudosWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let controle = WKUserContentController()

        // Antes da página abrir: restaura o progresso salvo e passa a copiar cada salvamento para o arquivo.
        var salvoJS = "null"
        if let salvo = Armazenamento.carregar(),
           let dados = try? JSONSerialization.data(withJSONObject: [salvo]),
           let lista = String(data: dados, encoding: .utf8) {
            salvoJS = "(\(lista))[0]"
        }
        let script = """
        (function(){
          var k='\(Armazenamento.chave)';
          try { var s = \(salvoJS); if (s) localStorage.setItem(k, s); } catch (e) {}
          var original = Storage.prototype.setItem;
          Storage.prototype.setItem = function(a, b) {
            original.call(this, a, b);
            if (a === k) { try { window.webkit.messageHandlers.salvar.postMessage(String(b)); } catch (e) {} }
          };
        })();
        """
        controle.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        controle.add(context.coordinator, name: "salvar")
        controle.addScriptMessageHandler(FotosPonte(), contentWorld: .page, name: "fotos")

        let config = WKWebViewConfiguration()
        config.userContentController = controle
        config.websiteDataStore = .default()
        config.setURLSchemeHandler(FotosEsquema(), forURLScheme: "foto")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.backgroundColor = .clear
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        if #available(iOS 16.4, *) { web.isInspectable = true }

        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "salvar", let texto = message.body as? String {
                Armazenamento.salvar(texto)
            }
        }

        // Links da web (videoaulas, PDFs) abrem no Safari; o app continua aberto.
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url, let esquema = url.scheme?.lowercased(),
               esquema == "http" || esquema == "https" {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url { UIApplication.shared.open(url) }
            return nil
        }
    }
}
