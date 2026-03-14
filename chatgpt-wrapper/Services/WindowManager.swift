//
//  WindowManager.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//
import AppKit

final class WindowManager {
    func bringAppToFront() {
        NSApp.activate(ignoringOtherApps: true)

        if let window = NSApp.windows.first {
            window.makeKeyAndOrderFront(nil)
        }
    }

    func hideApp() {
        NSApp.hide(nil)
    }

    func toggleMainWindow() {
        guard let window = NSApp.windows.first else {
            bringAppToFront()
            return
        }

        if NSApp.isActive, window.isVisible, window.isKeyWindow {
            hideApp()
        } else {
            bringAppToFront()
        }
    }
}
