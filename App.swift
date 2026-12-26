import Cocoa

@main
final class App: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    static func main() {
        let application = NSApplication.shared
        let delegate = App()
        application.delegate = delegate
        application.run()
        withExtendedLifetime(delegate) {}
    }
    let lease = DisplayLease()
    private var status: NSStatusItem!
    let panel = Panel()
    private let popover = NSPopover()
    private var deadlineTimer: Timer?
    private var displayTimer: Timer?
    private var minutes = 60

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let value = UserDefaults.standard.object(forKey:"minutes") as? Int, (0...10080).contains(value) {
            minutes = value
        }
        if let value = UserDefaults.standard.object(forKey:"custom") as? Int, (1...10080).contains(value) {
            panel.field.stringValue = String(value)
        }
        status = NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
        guard let button = status.button else { NSApp.terminate(nil); return }
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on:[.leftMouseUp,.rightMouseUp])
        let controller = NSViewController()
        controller.view = panel
        popover.contentViewController = controller
        popover.behavior = .transient
        popover.animates = false
        popover.delegate = self
        panel.onLanguage = { [weak self] in self?.refresh() }
        NotificationCenter.default.addObserver(self, selector:#selector(localeChanged),
            name:NSLocale.currentLocaleDidChangeNotification, object:nil)
        panel.onMode = { [weak self] mode in
            guard let self else { return }
            do {
                try self.lease.select(mode)
                self.scheduleDeadline()
                self.refresh()
            } catch { self.showError(error) }
        }
        panel.onToggle = { [weak self] in self?.toggle() }
        panel.onStart = { [weak self] n in self?.start(n) }
        panel.onQuit = { NSApp.terminate(nil) }
        NSWorkspace.shared.notificationCenter.addObserver(self,selector:#selector(wake),
            name:NSWorkspace.didWakeNotification,object:nil)
        refresh()
        #if TEST
        DispatchQueue.main.asyncAfter(deadline:.now()+0.45) { self.runTests() }
        #else
        // An in-place update may hand off a running timer by its absolute end time.
        if let seconds = Self.remainingSession(arguments:CommandLine.arguments, now:Date()) {
            do {
                try lease.start(seconds:seconds)
                scheduleDeadline()
                refresh()
            } catch {
                NSLog("Could not resume display timer: %@", error.localizedDescription)
            }
        }
        DispatchQueue.main.async { self.showWhenReady() }
        #endif
    }
    static func remainingSession(arguments:[String], now:Date) -> Int? {
        guard let index = arguments.firstIndex(of:"--resume-until"),
              arguments.indices.contains(index + 1),
              let end = TimeInterval(arguments[index + 1]) else { return nil }
        let remaining = (end - now.timeIntervalSince1970).rounded(.up)
        guard (1...604800).contains(remaining) else { return nil }
        return Int(remaining)
    }
    func applicationShouldHandleReopen(_ sender:NSApplication, hasVisibleWindows:Bool) -> Bool {
        show()
        return true
    }
    @objc private func clicked() {
        if NSApp.currentEvent?.type == .rightMouseUp || NSApp.currentEvent?.modifierFlags.contains(.control) == true {
            toggle()
        } else if popover.isShown {
            closePanel()
        } else {
            show()
        }
    }
    @objc private func localeChanged() {
        guard Language.saved == .system else { return }
        panel.localize()
        refresh()
    }
    // AppKit can briefly report a zero-height status item on launch.
    func showWhenReady(attempts:Int = 20) {
        if (status.button?.window?.frame.height ?? 0) > 0 { show() }
        else if attempts > 0 {
            DispatchQueue.main.asyncAfter(deadline:.now()+0.08) { self.showWhenReady(attempts:attempts-1) }
        }
    }
    func show() {
        guard let button = status?.button else { return }
        if panel.language != Language.saved.resolved() { panel.localize() }
        wake()
        NSApp.activate(ignoringOtherApps:true)
        if !popover.isShown { popover.show(relativeTo:button.bounds,of:button,preferredEdge:.minY) }
        panel.window?.makeKey()
        panel.window?.makeFirstResponder(nil)
        panel.toggle.setVisible(popover.isShown)
        scheduleDisplay()
    }
    func popoverDidShow(_ notification: Notification) {
        panel.toggle.setVisible(true)
        scheduleDisplay()
    }
    func closePanel() { popover.performClose(nil) }
    func popoverDidClose(_ notification: Notification) {
        displayTimer?.invalidate()
        displayTimer = nil
        panel.editingError = false
        panel.toggle.setVisible(false)
    }
    private func toggle() {
        if lease.active { stop() } else { start(minutes) }
    }
    func start(_ value:Int) {
        do {
            try lease.start(seconds:value*60)
            minutes = value
            UserDefaults.standard.set(value,forKey:"minutes")
            if value > 0 && panel.field.stringValue == String(value) {
                UserDefaults.standard.set(value,forKey:"custom")
            }
            panel.editingError = false
            scheduleDeadline()
            refresh()
        } catch { showError(error) }
    }
    private func showError(_ error: Error) {
        refresh()
        let alert = NSAlert(error:error)
        alert.messageText = panel.language.text("无法调整防睡眠设置", "Couldn’t change sleep prevention")
        alert.runModal()
    }
    private func stop() {
        deadlineTimer?.invalidate()
        deadlineTimer = nil
        lease.stop()
        panel.editingError = false
        refresh()
    }
    func scheduleDeadline() {
        deadlineTimer?.invalidate()
        deadlineTimer = nil
        guard let seconds = lease.remaining else { return }
        if seconds == 0 { stop(); return }
        deadlineTimer = Timer.scheduledTimer(withTimeInterval:Double(seconds), repeats:false) { [weak self] _ in
            self?.scheduleDeadline()
        }
    }
    @objc private func wake() {
        scheduleDeadline()
        refresh()
    }
    private func scheduleDisplay() {
        displayTimer?.invalidate()
        displayTimer = nil
        guard popover.isShown, lease.deadline != nil else { return }
        let t = Timer(timeInterval:1,repeats:true) { [weak self] _ in
            guard let self else { return }
            if self.lease.remaining == 0 { self.stop() }
            else { self.panel.refresh(self.lease,minutes:self.minutes) }
        }
        RunLoop.main.add(t,forMode:.common)
        displayTimer = t
    }
    func refresh() {
        panel.refresh(lease,minutes:minutes)
        status.button?.image = Winter.menuImage(active:lease.active)
        let state = panel.language.status(active:lease.active, minutes:minutes) + (lease.mode == .coding ? " · Vibe Coding" : "")
        status.button?.toolTip = state
        status.button?.setAccessibilityLabel(state)
        scheduleDisplay()
    }
    func applicationWillTerminate(_ notification:Notification) {
        lease.stop()
    }
}
