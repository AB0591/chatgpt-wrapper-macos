# Architecture

## Overview

The app is a native macOS desktop wrapper with four main layers:

1. App lifecycle
2. Window management
3. Embedded web view
4. Global hotkey handling

## Technology choices

### Swift + SwiftUI
Use SwiftUI for app structure and window composition where it keeps the code simple.

### WKWebView
Use WKWebView for rendering the ChatGPT web app.
Reasons:
- native Apple web view
- no Chromium bundle
- fewer moving parts than Electron
- easier to audit

### AppKit interop where needed
Use AppKit selectively for:
- NSWindow access and control
- app activation and focus
- global hotkey registration if needed

### Hotkey implementation
Prefer a small native implementation for global hotkeys.
Possible options:
- Carbon hotkey APIs for simplicity and reliability on macOS
- AppKit event handling where applicable

For v1, choose the most straightforward and auditable implementation.

## Proposed file structure

- ChatGPTWrapperApp.swift
- ContentView.swift
- WebView.swift
- WindowManager.swift
- HotkeyManager.swift
- AppState.swift
- SettingsView.swift

## Authentication model

The app does not manage login directly.
The user signs in through the ChatGPT website loaded inside WKWebView.
