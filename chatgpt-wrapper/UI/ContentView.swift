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

                Spacer(minLength: 8)

                Button("New Chat", action: appState.webViewStore.newChat)

                Button("New Chat with Context", action: appState.webViewStore.continueInNewChat)
                    .disabled(appState.webViewStore.isPreparingContinuation)
                    .help("For best results, first ask ChatGPT for a concise handoff summary in the current chat.")

                if appState.webViewStore.isPreparingContinuation {
                    ProgressView()
                        .controlSize(.small)
                }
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
        .alert(
            "Could Not Prepare Continuation",
            isPresented: Binding(
                get: { appState.webViewStore.continuationErrorMessage != nil },
                set: { shouldShow in
                    if !shouldShow {
                        appState.webViewStore.clearContinuationError()
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                appState.webViewStore.clearContinuationError()
            }
        } message: {
            Text(appState.webViewStore.continuationErrorMessage ?? "")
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
