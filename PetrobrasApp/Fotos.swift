import UIKit
import WebKit

/// Uma foto do álbum de estudos. Os nomes curtos são os mesmos usados no index.html.
struct FotoInfo: Codable {
    var id: String
    var d: String   // dia (aaaa-mm-dd)
    var s: String   // matérias, separadas por vírgula
    var l: String   // legenda
    var c: Double   // momento em que foi guardada
}

/// Guarda as fotos como arquivos dentro do app: a imagem, a miniatura e uma lista (album.json).
enum Album {
    struct Erro: LocalizedError {
        let errorDescription: String?
        init(_ texto: String) { errorDescription = texto }
    }

    static var pasta: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("fotos", isDirectory: true)
    }

    private static var lista: URL { pasta.appendingPathComponent("album.json") }

    static func arquivo(_ id: String, mini: Bool = false) throws -> URL {
        guard !id.isEmpty, id.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else {
            throw Erro("foto inválida")
        }
        return pasta.appendingPathComponent(mini ? "\(id)-mini.jpg" : "\(id).jpg")
    }

    /// Se a lista existir mas não puder ser lida, dá erro em vez de devolver vazio, para nunca sobrescrever o álbum.
    static func listar() throws -> [FotoInfo] {
        guard FileManager.default.fileExists(atPath: lista.path) else { return [] }
        return try JSONDecoder().decode([FotoInfo].self, from: Data(contentsOf: lista))
    }

    private static func gravar(_ fotos: [FotoInfo]) throws {
        try JSONEncoder().encode(fotos).write(to: lista, options: .atomic)
    }

    static func salvar(_ info: FotoInfo, foto: Data, mini: Data) throws {
        try FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
        var fotos = try listar()
        try foto.write(to: arquivo(info.id), options: .atomic)
        try mini.write(to: arquivo(info.id, mini: true), options: .atomic)
        fotos.append(info)
        try gravar(fotos)
    }

    static func editar(_ info: FotoInfo) throws {
        var fotos = try listar()
        guard let i = fotos.firstIndex(where: { $0.id == info.id }) else { throw Erro("foto não encontrada") }
        fotos[i] = info
        try gravar(fotos)
    }

    static func apagar(_ id: String) throws {
        let foto = try arquivo(id), mini = try arquivo(id, mini: true)
        try gravar(try listar().filter { $0.id != id })
        try? FileManager.default.removeItem(at: foto)
        try? FileManager.default.removeItem(at: mini)
    }
}

/// Recebe os pedidos da aba Fotos e responde para a página.
final class FotosPonte: NSObject, WKScriptMessageHandlerWithReply {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        do {
            replyHandler(try atender(message), nil)
        } catch {
            replyHandler(nil, error.localizedDescription)
        }
    }

    private func atender(_ message: WKScriptMessage) throws -> Any {
        guard let pedido = message.body as? [String: Any], let acao = pedido["acao"] as? String else {
            throw Album.Erro("pedido inválido")
        }
        switch acao {
        case "listar":
            return String(decoding: try JSONEncoder().encode(Album.listar()), as: UTF8.self)
        case "salvar":
            guard let foto = (pedido["foto"] as? String).flatMap({ Data(base64Encoded: $0) }), !foto.isEmpty,
                  let mini = (pedido["mini"] as? String).flatMap({ Data(base64Encoded: $0) }), !mini.isEmpty else {
                throw Album.Erro("imagem inválida")
            }
            try Album.salvar(info(pedido), foto: foto, mini: mini)
        case "editar":
            try Album.editar(info(pedido))
        case "apagar":
            try Album.apagar(pedido["id"] as? String ?? "")
        case "compartilhar":
            try compartilhar(Album.arquivo(pedido["id"] as? String ?? ""), de: message.webView)
        default:
            throw Album.Erro("pedido desconhecido")
        }
        return true
    }

    private func info(_ pedido: [String: Any]) throws -> FotoInfo {
        guard let info = pedido["info"] as? [String: Any] else { throw Album.Erro("dados inválidos") }
        return try JSONDecoder().decode(FotoInfo.self, from: JSONSerialization.data(withJSONObject: info))
    }

    private func compartilhar(_ arquivo: URL, de web: WKWebView?) throws {
        guard let web, let raiz = web.window?.rootViewController else { throw Album.Erro("tela indisponível") }
        let folha = UIActivityViewController(activityItems: [arquivo], applicationActivities: nil)
        folha.popoverPresentationController?.sourceView = web
        folha.popoverPresentationController?.sourceRect = CGRect(x: web.bounds.midX, y: web.bounds.maxY - 40, width: 1, height: 1)
        raiz.present(folha, animated: true)
    }
}

/// Entrega as imagens para a página: foto://foto/<id> (grande) e foto://mini/<id> (miniatura).
final class FotosEsquema: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        do {
            guard let url = urlSchemeTask.request.url else { throw URLError(.badURL) }
            let dados = try Data(contentsOf: Album.arquivo(url.lastPathComponent, mini: url.host == "mini"))
            urlSchemeTask.didReceive(URLResponse(url: url, mimeType: "image/jpeg",
                                                 expectedContentLength: dados.count, textEncodingName: nil))
            urlSchemeTask.didReceive(dados)
            urlSchemeTask.didFinish()
        } catch {
            urlSchemeTask.didFailWithError(error)
        }
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}
}
