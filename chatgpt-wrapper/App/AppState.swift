//
//  AppState.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//
import SwiftUI

@MainActor
final class AppState {
    private static let hotkeyShortcutDefaultsKey = "hotkeyShortcut"

    let windowManager: WindowManager
    let hotkeyManager: HotkeyManager
    let webViewStore: WebViewStore

    private(set) var hotkeyShortcut: HotkeyShortcut

    init(
        windowManager: WindowManager? = nil,
        hotkeyManager: HotkeyManager? = nil,
        webViewStore: WebViewStore? = nil
    ) {
        let windowManager = windowManager ?? WindowManager()
        let hotkeyManager = hotkeyManager ?? HotkeyManager()
        let webViewStore = webViewStore ?? WebViewStore()
        let hotkeyShortcut = Self.loadHotkeyShortcut()

        self.windowManager = windowManager
        self.hotkeyManager = hotkeyManager
        self.webViewStore = webViewStore
        self.hotkeyShortcut = hotkeyShortcut

        hotkeyManager.updateShortcut(hotkeyShortcut)
        hotkeyManager.onHotKeyPressed = { [weak windowManager] in
            windowManager?.toggleMainWindow()
        }
        hotkeyManager.start()
    }

    func updateHotkeyShortcut(_ shortcut: HotkeyShortcut) {
        guard hotkeyShortcut != shortcut else { return }

        hotkeyShortcut = shortcut
        UserDefaults.standard.set(shortcut.rawValue, forKey: Self.hotkeyShortcutDefaultsKey)
        hotkeyManager.updateShortcut(shortcut)
    }

    private static func loadHotkeyShortcut() -> HotkeyShortcut {
        guard
            let rawValue = UserDefaults.standard.string(forKey: hotkeyShortcutDefaultsKey),
            let shortcut = HotkeyShortcut(rawValue: rawValue)
        else {
            return .controlOptionSpace
        }

        return shortcut
    }
}
