import SwiftUI
import WebKit

struct RemoteImageView: UIViewRepresentable {
    let url: URL?
    enum Fit { case cover, contain }
    var fit: Fit = .cover
    var backgroundColor: UIColor = .clear

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = backgroundColor
        webView.scrollView.backgroundColor = backgroundColor
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard let url else {
            webView.loadHTMLString("", baseURL: nil)
            return
        }
        let absolute = RemoteImageView.absoluteURL(url)
        let object = fit == .cover ? "cover" : "contain"
        let html = """
        <!DOCTYPE html>
        <html><head>
        <meta name="viewport" content="width=device-width, initial-scale=1, user-scalable=no">
        <style>
            html, body { margin: 0; padding: 0; width: 100%; height: 100%; background: transparent; overflow: hidden; }
            img { width: 100%; height: 100%; object-fit: \(object); display: block; }
        </style>
        </head><body><img src="\(absolute.absoluteString)"></body></html>
        """
        webView.loadHTMLString(html, baseURL: absolute)
    }

    static func absoluteURL(_ url: URL) -> URL {
        if url.scheme != nil { return url }
        let path = url.absoluteString
        let trimmed = path.hasPrefix("/") ? path : "/" + path
        return URL(string: "https://wger.de" + trimmed) ?? url
    }
}
