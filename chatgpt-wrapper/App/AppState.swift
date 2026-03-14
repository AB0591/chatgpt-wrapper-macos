//
//  AppState.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//
import SwiftUI

final class AppState {

    let windowManager: WindowManager
    let hotkeyManager: HotkeyManager

    init(
        windowManager: WindowManager = WindowManager(),
        hotkeyManager: HotkeyManager = HotkeyManager()
    ) {
        self.windowManager = windowManager
        self.hotkeyManager = hotkeyManager
    }

}
