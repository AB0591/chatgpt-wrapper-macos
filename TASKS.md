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
- [ ] Implement `HotkeyManager`
- [ ] Register a default global shortcut
- [ ] Wire the shortcut to window toggle/focus
- [ ] Test behavior when app is backgrounded
- [ ] Keep implementation minimal and native where possible

## Milestone 5: Polish
- [ ] Add concise code comments where helpful
- [ ] Clean up naming and file structure
- [ ] Update `README.md` with build and run instructions
- [ ] Document limitations and known caveats

## Milestone 6: Optional improvements
- [ ] Persist window size and position
- [ ] Add simple navigation controls
- [ ] Add menu item integration
- [ ] Add configurable hotkey
- [ ] Add launch-at-login only if it remains small and well-contained
