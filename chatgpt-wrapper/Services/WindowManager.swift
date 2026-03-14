//
//  WindowManager.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//
import AppKit

@MainActor
final class WindowManager {
    private weak var mainWindow: NSWindow?

    func registerMainWindow(_ window: NSWindow?) {
        mainWindow = window
    }

    func showMainWindow() {
        guard let window = resolvedMainWindow() else {
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func focusMainWindow() {
        showMainWindow()
    }

    func bringAppToFront() {
        focusMainWindow()
    }

    func hideMainWindow() {
        guard let window = resolvedMainWindow() else {
            NSApp.hide(nil)
            return
        }

        window.orderOut(nil)
        NSApp.hide(nil)
    }

    func hideApp() {
        hideMainWindow()
    }

    func toggleMainWindow() {
        guard let window = resolvedMainWindow() else {
            showMainWindow()
            return
        }

        if NSApp.isActive, window.isVisible, window.isKeyWindow {
            hideMainWindow()
        } else {
            showMainWindow()
        }
    }

    private func resolvedMainWindow() -> NSWindow? {
        if let mainWindow {
            return mainWindow
        }

        let window = NSApp.windows.first(where: \.canBecomeKey)
        mainWindow = window
        return window
    }
}
