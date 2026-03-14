//
//  WebView.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//

import SwiftUI
import WebKit

struct WebView: NSViewRepresentable {
    private static let chatGPTURL = URL(string: "https://chatgpt.com")!

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        let request = URLRequest(url: Self.chatGPTURL)

        webView.load(request)

        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
    }
}
