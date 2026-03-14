//
//  HotkeyManager.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/13/26.
//
import Carbon.HIToolbox

private let hotKeyEventHandler: EventHandlerUPP = { _, event, _ in
    Task { @MainActor in
        HotkeyManager.handleHotKeyEvent(event)
    }

    return noErr
}

enum HotkeyShortcut: String, CaseIterable, Identifiable {
    case controlOptionSpace
    case controlOptionReturn
    case controlOptionSlash

    var id: String { rawValue }

    var title: String {
        switch self {
        case .controlOptionSpace:
            return "Control-Option-Space"
        case .controlOptionReturn:
            return "Control-Option-Return"
        case .controlOptionSlash:
            return "Control-Option-Slash"
        }
    }

    var keyCode: UInt32 {
        switch self {
        case .controlOptionSpace:
            return UInt32(kVK_Space)
        case .controlOptionReturn:
            return UInt32(kVK_Return)
        case .controlOptionSlash:
            return UInt32(kVK_ANSI_Slash)
        }
    }

    var modifiers: UInt32 {
        UInt32(controlKey | optionKey)
    }
}

final class HotkeyManager {
    private static let hotKeyID: EventHotKeyID = {
        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = 0x43575052
        hotKeyID.id = 1
        return hotKeyID
    }()

    private static weak var activeManager: HotkeyManager?
    private static var eventHandlerInstalled = false

    var onHotKeyPressed: (@MainActor () -> Void)?

    private var hotKeyRef: EventHotKeyRef?
    private var shortcut: HotkeyShortcut = .controlOptionSpace

    func updateShortcut(_ shortcut: HotkeyShortcut) {
        guard self.shortcut != shortcut else { return }

        let wasStarted = hotKeyRef != nil
        if wasStarted {
            stop()
        }

        self.shortcut = shortcut

        if wasStarted {
            start()
        }
    }

    func start() {
        guard hotKeyRef == nil else { return }

        Self.installEventHandlerIfNeeded()
        Self.activeManager = self

        var hotKeyRef: EventHotKeyRef?
        let status = RegisterEventHotKey(
            shortcut.keyCode,
            shortcut.modifiers,
            Self.hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )

        guard status == noErr else { return }

        self.hotKeyRef = hotKeyRef
    }

    func stop() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }

        if Self.activeManager === self {
            Self.activeManager = nil
        }
    }

    deinit {
        stop()
    }

    static func handleHotKeyEvent(_ event: EventRef?) {
        guard let event else { return }

        var hotKeyID = EventHotKeyID()
        let status = GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
        )

        guard
            status == noErr,
            hotKeyID.signature == hotKeyIDSignature,
            hotKeyID.id == hotKeyIDValue
        else {
            return
        }

        activeManager?.onHotKeyPressed?()
    }

    private static func installEventHandlerIfNeeded() {
        guard !eventHandlerInstalled else { return }

        // One Carbon handler is enough because v1 only registers a single hotkey.
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            hotKeyEventHandler,
            1,
            &eventType,
            nil,
            nil
        )

        eventHandlerInstalled = true
    }

    private static let hotKeyIDSignature = hotKeyID.signature
    private static let hotKeyIDValue = hotKeyID.id
}
