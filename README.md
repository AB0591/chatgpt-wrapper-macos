# ChatGPT Wrapper for macOS

A small, auditable macOS desktop wrapper for ChatGPT built with native Apple frameworks.

## Goals

- Native macOS app
- Global hotkey to show/hide or focus the app window
- Embedded ChatGPT web UI via WKWebView
- Small, understandable codebase
- Minimal dependencies
- No telemetry, analytics, or auto-update
- No credential interception
- No screen scraping or DOM hacks

## v1 Scope

- Swift + SwiftUI app
- Single main window
- WKWebView loading ChatGPT
- Global hotkey
- Configurable shortcut in app settings or a simple constant for v1
- Basic menu bar integration optional
- Standard navigation controls optional

## Non-Goals for v1

- Reverse engineering the official ChatGPT macOS app
- Bypassing OpenAI authentication
- Injecting custom scripts into ChatGPT internals
- Intercepting cookies, tokens, or credentials
- Custom browser engine
- Automatic updates
- Screen capture or system-wide content reading

## Development philosophy

- Prefer native Apple APIs
- Keep the first version narrow and stable
- Make each change easy to audit
- Stop after each milestone for review
