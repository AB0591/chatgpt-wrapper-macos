# Build Tasks

## Milestone 1: Skeleton app
- [x] Create a new macOS SwiftUI app project
- [x] Create project groups for App, UI, Services, and Web
- [x] Add a basic main window
- [x] Replace default template content with a placeholder content view
- [x] Add AppState as a simple shared app container
- [x] Add placeholder service types for WindowManager and HotkeyManager
- [x] Confirm the app builds successfully
- [x] Confirm the app runs successfully

## Milestone 2: Embed ChatGPT
- [x] Add a WKWebView-based macOS wrapper in `Web/WebView.swift`
- [x] Load ChatGPT in the main content area
- [x] Replace the placeholder body content with the web view
- [x] Confirm normal navigation and rendering
- [x] Confirm login is possible through the web view
- [x] Keep implementation native-only with no third-party dependencies
- [x] Do not add script injection or auth interception

## Milestone 3: Window management
- [x] Expand `WindowManager` abstraction
- [x] Implement reliable show, focus, hide, and toggle behavior
- [x] Ensure app activation is reliable across focus changes
- [x] Make behavior easy to audit and understand

## Milestone 4: Global hotkey
- [x] Implement `HotkeyManager`
- [x] Register a default global shortcut
- [x] Wire the shortcut to window toggle/focus
- [x] Test behavior when app is backgrounded
- [x] Keep implementation minimal and native where possible

## Milestone 5: Polish
- [x] Add concise code comments where helpful
- [x] Clean up naming and file structure
- [x] Update `README.md` with build and run instructions
- [x] Document limitations and known caveats

## Milestone 6: Optional improvements
- [x] Persist window size and position
- [x] Add simple navigation controls
- [x] Add menu item integration
- [x] Add configurable hotkey
- [ ] Add launch-at-login only if it remains small and well-contained

## Milestone 7: Native downloads
- [x] Extend the `WKWebView` wrapper to support native downloads
- [x] Add minimal download policy handling for downloadable responses and links
- [x] Implement a `WKDownloadDelegate` for save lifecycle events
- [x] Present a native `NSSavePanel` to choose the destination file path
- [x] Allow user-selected file write access for saved downloads
- [x] Preserve the current no-injection, no-auth-interception approach
- [x] Confirm image downloads from ChatGPT can be saved successfully
- [x] Confirm non-image file downloads use the same native save flow
- [x] Confirm cancelled saves and failed downloads are handled safely
- [x] Keep the implementation minimal, native-only, and easy to audit

## Milestone 8: Long-chat continuation aid
- [x] Add a direct `New Chat` action next to the continuation action
- [x] Add a permanent `New Chat with Context` action in the top controls
- [x] Extract a limited recent context snapshot from the current conversation
- [x] Open a fresh ChatGPT thread and populate the composer with a continuation prompt
- [x] Keep the user in control by not auto-sending the draft
- [x] Fail safely when DOM detection or prompt population is unavailable
- [x] Update docs for the new behavior
- [x] Keep the implementation minimal, native-only, and easy to audit
