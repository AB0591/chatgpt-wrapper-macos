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
        self.windowManager = windowManager ?? WindowManager()
        self.hotkeyManager = hotkeyManager ?? HotkeyManager()
    }

}
