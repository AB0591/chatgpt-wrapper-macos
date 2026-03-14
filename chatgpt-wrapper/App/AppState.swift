//
//  AppState.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//
import SwiftUI

@MainActor
final class AppState {

    let windowManager: WindowManager
    let hotkeyManager: HotkeyManager

    init(
        windowManager: WindowManager? = nil,
        hotkeyManager: HotkeyManager? = nil
    ) {
        let windowManager = windowManager ?? WindowManager()
        let hotkeyManager = hotkeyManager ?? HotkeyManager()

        self.windowManager = windowManager
        self.hotkeyManager = hotkeyManager

        hotkeyManager.onHotKeyPressed = { [weak windowManager] in
            windowManager?.toggleMainWindow()
        }
        hotkeyManager.start()
    }

}
