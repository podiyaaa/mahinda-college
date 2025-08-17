import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    var onLinkClick: ((URL) -> Bool)?
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(context.coordinator, name: "nestedWebView")
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url))
        
        // Inject JavaScript to intercept link clicks
//        let script = WKUserScript(source: """
//            document.addEventListener('click', function(e) {
//                var link = e.target.closest('a');
//                if (link) {
//                    e.preventDefault();
//                    window.webkit.messageHandlers.nestedWebView.postMessage({
//                        type: 'linkClick',
//                        url: link.href
//                    });
//                }
//            }, true);
//        """, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        
//        webView.configuration.userContentController.addUserScript(script)
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        // Update logic if needed
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: WebView
        
        init(_ parent: WebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let dict = message.body as? [String: Any],
                  let type = dict["type"] as? String,
                  let urlString = dict["url"] as? String,
                  let url = URL(string: urlString) else {
                return
            }
            
            if type == "linkClick" {
//                DispatchQueue.main.async {
//                    if !(self.parent.onLinkClick?(url) ?? false) {
//                        // If not handled by parent, load in current WebView
//                        webView.load(URLRequest(url: url))
//                    }
//                }
            }
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if navigationAction.navigationType == .linkActivated,
               let url = navigationAction.request.url {
                if parent.onLinkClick?(url) ?? false {
                    decisionHandler(.cancel)
                    return
                }
            }
            decisionHandler(.allow)
        }
    }
}

struct NestedWebView: View {
    let url: URL
    @State private var isLoading = false
    @State private var showChildWebView = false
    @State private var childURL: URL?
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            WebView(url: url, isLoading: $isLoading) { clickedURL in
                // Handle link clicks
                if shouldOpenInNewWebView(clickedURL) {
                    childURL = clickedURL
                    showChildWebView = true
                    return true
                }
                return false
            }
            .overlay(
                isLoading ? 
                    ProgressView("Loading...")
                        .progressViewStyle(CircularProgressViewStyle())
                        .background(Color.white.opacity(0.8))
                    : nil
            )
        }
        .navigationBarItems(trailing: Button(action: {
            presentationMode.wrappedValue.dismiss()
        }) {
            Image(systemName: "xmark.circle.fill")
                .foregroundColor(.gray)
        })
        .sheet(isPresented: $showChildWebView, onDismiss: {
            childURL = nil
        }) {
            if let childURL = childURL {
                NavigationView {
                    NestedWebView(url: childURL)
                }
            }
        }
    }
    
    private func shouldOpenInNewWebView(_ url: URL) -> Bool {
        // Add your logic here to determine if a URL should open in a new WebView
        // For example, you might want to open external links in a new WebView
        return url.host != self.url.host
    }
}
