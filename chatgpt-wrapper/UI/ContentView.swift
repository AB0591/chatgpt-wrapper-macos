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
        WebView()
            // Capture the host window so AppKit window actions stay deterministic.
            .background(WindowAccessor { window in
                appState.windowManager.registerMainWindow(window)
            })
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
