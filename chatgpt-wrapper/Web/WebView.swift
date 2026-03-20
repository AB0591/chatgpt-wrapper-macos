//
//  WebView.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//

import SwiftUI
import WebKit
import Combine
import AppKit

@MainActor
private final class SecondaryWebWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?
    var onClose: (() -> Void)?

    func openWindow(with configuration: WKWebViewConfiguration) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: configuration)
        let contentView = NSView(frame: NSRect(x: 0, y: 0, width: 1100, height: 760))

        webView.autoresizingMask = [.width, .height]
        webView.frame = contentView.bounds
        contentView.addSubview(webView)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1100, height: 760),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "ChatGPT Wrapper"
        window.center()
        window.contentView = contentView
        window.delegate = self
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)

        NSApp.activate(ignoringOtherApps: true)

        self.window = window
        return webView
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
        onClose?()
    }
}

@MainActor
private final class SecondaryWebWindowStore {
    private var controllers: [ObjectIdentifier: SecondaryWebWindowController] = [:]

    func openWindow(with configuration: WKWebViewConfiguration) -> WKWebView {
        let controller = SecondaryWebWindowController()
        let identifier = ObjectIdentifier(controller)
        controller.onClose = { [weak self] in
            self?.controllers.removeValue(forKey: identifier)
        }
        controllers[identifier] = controller

        return controller.openWindow(with: configuration)
    }
}

@MainActor
final class WebViewStore: ObservableObject {
    @Published private(set) var canGoBack = false
    @Published private(set) var canGoForward = false
    @Published private(set) var isLoading = false
    @Published private(set) var isPreparingContinuation = false
    @Published var continuationErrorMessage: String?

    fileprivate weak var webView: WKWebView?
    private let conversationManager: ConversationManager
    private var pendingContinuationPrompt: String?
    private var pendingContinuationAttemptCount = 0

    init(conversationManager: ConversationManager? = nil) {
        self.conversationManager = conversationManager ?? ConversationManager()
    }

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }

    func reload() {
        webView?.reload()
    }

    func newChat() {
        guard let webView else { return }

        webView.load(URLRequest(url: ConversationManager.freshChatURL))
    }

    func continueInNewChat() {
        guard let webView, !isPreparingContinuation else { return }

        continuationErrorMessage = nil
        isPreparingContinuation = true

        conversationManager.buildContinuationPrompt(in: webView) { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let prompt):
                pendingContinuationPrompt = prompt
                pendingContinuationAttemptCount = 0
                webView.load(URLRequest(url: ConversationManager.freshChatURL))
            case .failure(let error):
                isPreparingContinuation = false
                continuationErrorMessage = error.errorDescription
            }
        }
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

    fileprivate func handleNavigationStarted(_ webView: WKWebView) {
        updateState(from: webView)
    }

    fileprivate func handleNavigationFinished(_ webView: WKWebView) {
        updateState(from: webView)

        if pendingContinuationPrompt != nil {
            applyPendingContinuationPrompt()
        }
    }

    fileprivate func handleNavigationFailed(_ webView: WKWebView) {
        updateState(from: webView)

        if pendingContinuationPrompt != nil {
            pendingContinuationPrompt = nil
            pendingContinuationAttemptCount = 0
            isPreparingContinuation = false
            continuationErrorMessage = ConversationManagerError.unavailableComposer.errorDescription
        }
    }

    func clearContinuationError() {
        continuationErrorMessage = nil
    }

    private func applyPendingContinuationPrompt() {
        let delay = pendingContinuationAttemptCount == 0 ? 0.35 : 0.8

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard
                let self,
                let webView = self.webView,
                let prompt = self.pendingContinuationPrompt
            else {
                return
            }

            self.conversationManager.populateComposer(with: prompt, in: webView) { success in
                if success {
                    self.pendingContinuationPrompt = nil
                    self.pendingContinuationAttemptCount = 0
                    self.isPreparingContinuation = false
                    return
                }

                if self.pendingContinuationAttemptCount < 1 {
                    self.pendingContinuationAttemptCount += 1
                    self.applyPendingContinuationPrompt()
                    return
                }

                self.pendingContinuationPrompt = nil
                self.pendingContinuationAttemptCount = 0
                self.isPreparingContinuation = false
                self.continuationErrorMessage = ConversationManagerError.unavailableComposer.errorDescription
            }
        }
    }
}

struct WebView: NSViewRepresentable {
    let store: WebViewStore

    private static let chatGPTURL = URL(string: "https://chatgpt.com")!
    private static let secondaryWindowStore = SecondaryWebWindowStore()

    func makeCoordinator() -> Coordinator {
        Coordinator(store: store)
    }

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        let request = URLRequest(url: Self.chatGPTURL)

        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.load(request)
        store.attachWebView(webView)

        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        store.attachWebView(nsView)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
        private let store: WebViewStore

        init(store: WebViewStore) {
            self.store = store
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            store.handleNavigationStarted(webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            store.handleNavigationFinished(webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            store.handleNavigationFailed(webView)
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            store.handleNavigationFailed(webView)
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            guard navigationAction.targetFrame == nil else {
                return nil
            }

            return WebView.secondaryWindowStore.openWindow(with: configuration)
        }

        func webView(
            _ webView: WKWebView,
            runOpenPanelWith parameters: WKOpenPanelParameters,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping ([URL]?) -> Void
        ) {
            let openPanel = NSOpenPanel()
            openPanel.allowsMultipleSelection = parameters.allowsMultipleSelection
            openPanel.canChooseDirectories = false
            openPanel.canChooseFiles = true
            openPanel.resolvesAliases = true

            if let window = webView.window ?? NSApp.keyWindow {
                openPanel.beginSheetModal(for: window) { result in
                    completionHandler(result == .OK ? openPanel.urls : nil)
                }
            } else {
                completionHandler(openPanel.runModal() == .OK ? openPanel.urls : nil)
            }
        }

        func webView(
            _ webView: WKWebView,
            navigationAction: WKNavigationAction,
            didBecome download: WKDownload
        ) {
            configure(download)
        }

        func webView(
            _ webView: WKWebView,
            navigationResponse: WKNavigationResponse,
            didBecome download: WKDownload
        ) {
            configure(download)
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationResponse: WKNavigationResponse,
            decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
        ) {
            if navigationResponse.canShowMIMEType {
                decisionHandler(.allow)
            } else {
                decisionHandler(.download)
            }
        }

        func download(
            _ download: WKDownload,
            decideDestinationUsing response: URLResponse,
            suggestedFilename: String,
            completionHandler: @escaping (URL?) -> Void
        ) {
            let savePanel = NSSavePanel()
            savePanel.nameFieldStringValue = suggestedFilename
            savePanel.canCreateDirectories = true
            savePanel.isExtensionHidden = false

            if let fileURL = response.url?.lastPathComponent, !fileURL.isEmpty {
                savePanel.title = "Save \(fileURL)"
            }

            savePanel.begin { result in
                completionHandler(result == .OK ? savePanel.url : nil)
            }
        }

        func downloadDidFinish(_ download: WKDownload) {}

        func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {}

        private func configure(_ download: WKDownload) {
            download.delegate = self
        }
    }
}
