import Cocoa
import IOKit.pwr_mgt
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!
    private var displayAssertion: IOPMAssertionID = 0
    private var systemAssertion: IOPMAssertionID = 0
    private var active = false

    func applicationDidFinishLaunching(_ note: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        if CommandLine.arguments.contains("--on") { setActive(true) }
        refresh()
    }

    func applicationWillTerminate(_ note: Notification) { setActive(false) }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        let wantsMenu = event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true
        if wantsMenu { showMenu() } else { setActive(!active); refresh() }
    }

    private func setActive(_ on: Bool) {
        if on && !active {
            let reason = "Coffee Cup is keeping the Mac awake" as CFString
            let a = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                                IOPMAssertionLevel(kIOPMAssertionLevelOn), reason, &displayAssertion)
            let b = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                                                IOPMAssertionLevel(kIOPMAssertionLevelOn), reason, &systemAssertion)
            active = (a == kIOReturnSuccess && b == kIOReturnSuccess)
        } else if !on && active {
            IOPMAssertionRelease(displayAssertion)
            IOPMAssertionRelease(systemAssertion)
            displayAssertion = 0; systemAssertion = 0
            active = false
        }
    }

    private func refresh() {
        guard let button = item.button else { return }
        let name = active ? "cup.and.saucer.fill" : "cup.and.saucer"
        let image = NSImage(systemSymbolName: name, accessibilityDescription: "Coffee Cup")
        image?.isTemplate = true
        button.image = image
        button.appearsDisabled = !active
        button.toolTip = active ? "Awake: click to let the Mac sleep again" : "Click to keep the Mac awake"
    }

    private func showMenu() {
        let menu = NSMenu()
        let status = NSMenuItem(title: active ? "Keeping your Mac awake" : "Mac can sleep normally", action: nil, keyEquivalent: "")
        status.isEnabled = false
        menu.addItem(status)
        menu.addItem(.separator())
        let toggle = NSMenuItem(title: active ? "Turn Off" : "Turn On", action: #selector(toggleFromMenu), keyEquivalent: "")
        toggle.target = self
        menu.addItem(toggle)
        let login = NSMenuItem(title: "Open at Login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit Coffee Cup", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
        item.menu = menu
        item.button?.performClick(nil)
        item.menu = nil
    }

    @objc private func toggleFromMenu() { setActive(!active); refresh() }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch { NSSound.beep() }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
