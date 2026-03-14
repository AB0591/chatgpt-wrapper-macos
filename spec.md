# Product Spec

## Product name
ChatGPT Wrapper for macOS

## Objective
Build a simple native macOS application that wraps the ChatGPT web experience in a desktop window and can be summoned with a global hotkey.

## Primary user story
As a macOS user on Intel or Apple Silicon,
I want to press a global shortcut from anywhere,
so I can instantly bring up ChatGPT in a focused app window.

## Core requirements

1. The app must be written in Swift using SwiftUI where practical.
2. The web content must be shown using WKWebView.
3. The app must support a global hotkey that works when the app is not focused.
4. Pressing the hotkey should:
   - show the window if hidden
   - bring it to the front if behind other apps
   - optionally hide it if already frontmost
5. The codebase must be minimal and easy to audit.
6. The app must not intercept credentials or manipulate ChatGPT auth flows.
7. The app must rely on normal user login through the web view.
8. The app must not inject scripts into the ChatGPT page in v1.
9. The app must build cleanly in Xcode with clear structure and comments.
10. The app must run on modern macOS versions that still support Intel Macs where feasible.

## Nice-to-have requirements

1. Remember window size and position
2. Basic back/forward/reload controls
3. Menu item for Show/Hide ChatGPT
4. Launch at login, but not in v1 unless trivial and well-contained
5. A preferences screen for changing the hotkey

## Security constraints

1. No telemetry
2. No analytics SDKs
3. No auto-update framework
4. No hidden background networking other than loading ChatGPT
5. No storage of passwords or tokens beyond normal WKWebView behavior
6. No private APIs
7. No accessibility permission requirement in v1 unless absolutely necessary

## Acceptance criteria

1. App launches to a window containing ChatGPT
2. User can log in normally through the web view
3. Global hotkey works from any app
4. Hotkey reliably toggles or focuses the app window
5. Build succeeds without external dependencies unless clearly justified
6. Code organization is understandable to a careful reviewer
7. README documents architecture and limitations
