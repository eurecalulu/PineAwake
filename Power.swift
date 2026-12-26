import Foundation
import IOKit.pwr_mgt

enum WakeMode: String {
    case display, coding
    var assertion: String {
        self == .display ? "PreventUserIdleDisplaySleep" : "PreventUserIdleSystemSleep"
    }
}

final class DisplayLease {
    private(set) var mode = WakeMode(rawValue: UserDefaults.standard.string(forKey:"mode") ?? "") ?? .display

    private var id: IOPMAssertionID?
    private let clock = ContinuousClock()
    private(set) var deadline: ContinuousClock.Instant?
    var active: Bool { id != nil }

    var remaining: Int? {
        guard let deadline else { return nil }
        let d = clock.now.duration(to: deadline).components
        return max(0, Int(d.seconds) + (d.attoseconds > 0 ? 1 : 0))
    }

    func select(_ next: WakeMode) throws {
        guard mode != next else { return }
        if active {
            let seconds = remaining
            if seconds == 0 { stop() }
            else { try acquire(next, seconds:seconds ?? 0) }
        }
        mode = next
        UserDefaults.standard.set(mode.rawValue, forKey:"mode")
    }

    // Acquire the replacement first so a failed request preserves the current session.
    func start(seconds: Int) throws {
        precondition(seconds >= 0)
        try acquire(mode, seconds:seconds)
        deadline = seconds > 0 ? clock.now.advanced(by: .seconds(seconds)) : nil
    }

    private func acquire(_ kind: WakeMode, seconds: Int) throws {
        var token: IOPMAssertionID = 0
        let result = IOPMAssertionCreateWithDescription(
            kind.assertion as CFString, ("PineAwake - " + kind.rawValue) as CFString,
            nil, nil, nil, Double(seconds), "TimeoutActionRelease" as CFString, &token)
        guard result == kIOReturnSuccess else {
            throw NSError(domain: NSMachErrorDomain, code: Int(result))
        }
        if let id { IOPMAssertionRelease(id) }
        id = token
    }

    func stop() {
        if let id { IOPMAssertionRelease(id) }
        id = nil
        deadline = nil
    }
    deinit { stop() }
}
