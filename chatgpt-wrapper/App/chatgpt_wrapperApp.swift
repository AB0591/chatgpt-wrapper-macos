//
//  chatgpt_wrapperApp.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//

import SwiftUI

@main
struct ChatGPTWrapperApp: App {
    private let appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView(appState: appState)
                .frame(minWidth: 900, minHeight: 650)
        }
        .commands {
            CommandMenu("ChatGPT Wrapper") {
                Button("Focus ChatGPT Wrapper") {
                    appState.windowManager.focusMainWindow()
                }
                .keyboardShortcut("0", modifiers: [.command, .shift])

                Button("Toggle ChatGPT Wrapper") {
                    appState.windowManager.toggleMainWindow()
                }

                Divider()

                Button("Back") {
                    appState.webViewStore.goBack()
                }
                .disabled(!appState.webViewStore.canGoBack)

                Button("Forward") {
                    appState.webViewStore.goForward()
                }
                .disabled(!appState.webViewStore.canGoForward)

                Button("Reload") {
                    appState.webViewStore.reload()
                }
                .keyboardShortcut("r", modifiers: [.command])
            }
        }

        Settings {
            SettingsView(appState: appState)
            .frame(width: 420, height: 220)
        }
    }
}

private struct SettingsView: View {
    let appState: AppState

    @State private var selectedHotkey: HotkeyShortcut

    init(appState: AppState) {
        self.appState = appState
        _selectedHotkey = State(initialValue: appState.hotkeyShortcut)
    }

    var body: some View {
        Form {
            Picker("Global Hotkey", selection: $selectedHotkey) {
                ForEach(HotkeyShortcut.allCases) { shortcut in
                    Text(shortcut.title).tag(shortcut)
                }
            }

            Text("Changes take effect immediately.")
                .foregroundStyle(.secondary)

            Text("Launch at login is still intentionally omitted to keep v1 small.")
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .onChange(of: selectedHotkey) { _, newValue in
            appState.updateHotkeyShortcut(newValue)
        }
    }
}
