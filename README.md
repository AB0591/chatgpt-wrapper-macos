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

## Project structure

- `chatgpt-wrapper/App`: app lifecycle and shared state
- `chatgpt-wrapper/UI`: SwiftUI views and AppKit bridge helpers
- `chatgpt-wrapper/Services`: window and hotkey management
- `chatgpt-wrapper/Web`: `WKWebView` wrapper

## Build and run

1. Open `chatgpt-wrapper/chatgpt-wrapper.xcodeproj` in Xcode.
2. Select the `chatgpt-wrapper` scheme and a macOS destination such as `My Mac`.
3. Build and run the app.
4. Sign in to ChatGPT through the embedded web view.

From the command line, use full Xcode instead of Command Line Tools:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -project chatgpt-wrapper/chatgpt-wrapper.xcodeproj \
  -scheme chatgpt-wrapper \
  -configuration Debug \
  -destination 'platform=macOS' \
  -derivedDataPath /tmp/chatgpt-wrapper-derived \
  build
```

## Current behavior

- ChatGPT loads in a native `WKWebView`
- Window size and position are restored automatically
- Default global hotkey: `Control-Option-Space`
- Hotkey can be changed in the Settings window
- Basic back, forward, and reload controls are available
- Menu commands include focus, toggle, back, forward, and reload
- Normal web-based ChatGPT login flow inside the app
- The top navigation area includes `New Chat` and `New Chat with Context` actions
- The continuation action prepares a draft prompt in a fresh chat, but does not auto-send it

## Limitations and caveats

- v1 depends on the ChatGPT website and its normal web authentication flow
- Launch at login is intentionally not included yet
- No JavaScript injection, cookie interception, or credential handling
- No telemetry, analytics, or auto-update framework
- Window behavior is implemented for a single main window
- Continuation prompt insertion uses small DOM heuristics and may need adjustment if ChatGPT changes its page structure
