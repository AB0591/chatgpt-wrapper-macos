//
//  WebView.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//

import SwiftUI
import WebKit
import Combine

@MainActor
final class WebViewStore: ObservableObject {
    @Published private(set) var canGoBack = false
    @Published private(set) var canGoForward = false
    @Published private(set) var isLoading = false

    fileprivate weak var webView: WKWebView?

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }

    func reload() {
        webView?.reload()
    }

    func attachWebView(_ webView: WKWebView) {
        self.webView = webView
        updateState(from: webView)
    }

    fileprivate func updateState(from webView: WKWebView) {
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        isLoading = webView.isLoading
    }
}

struct WebView: NSViewRepresentable {
    let store: WebViewStore

    private static let chatGPTURL = URL(string: "https://chatgpt.com")!

    func makeCoordinator() -> Coordinator {
        Coordinator(store: store)
    }

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        let request = URLRequest(url: Self.chatGPTURL)

        webView.navigationDelegate = context.coordinator
        webView.load(request)
        store.attachWebView(webView)

        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        store.attachWebView(nsView)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let store: WebViewStore

        init(store: WebViewStore) {
            self.store = store
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            store.updateState(from: webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            store.updateState(from: webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            store.updateState(from: webView)
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            store.updateState(from: webView)
        }
    }
}
