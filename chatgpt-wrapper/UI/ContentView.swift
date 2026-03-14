//
//  ContentView.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//

import SwiftUI
import AppKit

struct ContentView: View {
    let appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button(action: appState.webViewStore.goBack) {
                    Label("Back", systemImage: "chevron.left")
                }
                .disabled(!appState.webViewStore.canGoBack)

                Button(action: appState.webViewStore.goForward) {
                    Label("Forward", systemImage: "chevron.right")
                }
                .disabled(!appState.webViewStore.canGoForward)

                Button(action: appState.webViewStore.reload) {
                    Label("Reload", systemImage: appState.webViewStore.isLoading ? "hourglass" : "arrow.clockwise")
                }

                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Divider()

            WebView(store: appState.webViewStore)
                // Capture the host window so AppKit window actions stay deterministic.
                .background(WindowAccessor { window in
                    if let window {
                        window.setFrameAutosaveName("ChatGPTWrapperMainWindow")
                    }
                    appState.windowManager.registerMainWindow(window)
                })
        }
    }
}

private struct WindowAccessor: NSViewRepresentable {
    let onResolve: (NSWindow?) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()

        DispatchQueue.main.async {
            onResolve(view.window)
        }

        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            onResolve(nsView.window)
        }
    }
}
