//
//  ContentView.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//

import SwiftUI

struct ContentView: View {
    let appState: AppState

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("ChatGPT Wrapper")
                    .font(.largeTitle)
                    .fontWeight(.semibold)

                Text("Milestone 1 skeleton is in place.")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    Label("SwiftUI app shell created", systemImage: "checkmark.circle")
                    Label("AppState wiring created", systemImage: "checkmark.circle")
                    Label("WindowManager placeholder created", systemImage: "checkmark.circle")
                    Label("HotkeyManager placeholder created", systemImage: "checkmark.circle")
                    Label("WebView wrapper placeholder will be added next", systemImage: "circle")
                }
                .font(.body)

                Divider()

                Text("Next recommended step: replace this placeholder area with WKWebView in Milestone 2.")
                    .foregroundStyle(.secondary)

                Spacer()

                HStack {
                    Spacer()
                    Button("Bring App to Front") {
                        appState.windowManager.bringAppToFront()
                    }
                }
            }
            .padding(24)
        }
    }
}
