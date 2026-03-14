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
            CommandGroup(after: .appInfo) {
                Button("Focus ChatGPT Wrapper") {
                    appState.windowManager.focusMainWindow()
                }
                .keyboardShortcut("0", modifiers: [.command, .shift])
            }
        }

        Settings {
            PlaceholderView(
                title: "Settings",
                message: "Settings will be added in a later milestone."
            )
            .frame(width: 420, height: 220)
        }
    }
}
