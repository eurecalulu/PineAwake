import Cocoa
import ImageIO

extension App {
    private func checkPower(_ count:Int) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath:"/usr/bin/pmset")
        process.arguments = ["-g","assertions"]
        let pipe = Pipe()
        process.standardOutput = pipe
        try! process.run()
        let output = String(decoding:pipe.fileHandleForReading.readDataToEndOfFile(),as:UTF8.self)
        let lines = output.split(separator:"\n").filter { $0.contains("pid \(ProcessInfo.processInfo.processIdentifier)(") && $0.contains("PreventUserIdle") }
        print("expected",count,"actual",lines)
        fflush(stdout)
        if lines.count != count { print(output); fflush(stdout) }
        precondition(lines.count == count && lines.allSatisfy { $0.contains(lease.mode.assertion) })
    }
    private func snapshot(_ name:String) {
        panel.toggle.preview(lease.active ? 1 : 0)
        panel.displayIfNeeded()
        let rep = panel.bitmapImageRepForCachingDisplay(in:panel.bounds)!
        panel.cacheDisplay(in:panel.bounds,to:rep)
        try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/"+name+".png"))
    }
    private func demo(_ name:String) {
        let url = URL(fileURLWithPath:"build/"+name+".gif")
        let out = CGImageDestinationCreateWithURL(url as CFURL,"com.compuserve.gif" as CFString, 47, nil)!
        CGImageDestinationSetProperties(out,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
        func frame(_ progress:CGFloat, _ hover:CGFloat = 0, _ pulse:CGFloat = 1, _ delay:Double = 0.08) {
            panel.toggle.preview(progress,hover:hover,pulse:pulse)
            panel.displayIfNeeded()
            let rep = panel.bitmapImageRepForCachingDisplay(in:panel.bounds)!
            panel.cacheDisplay(in:panel.bounds,to:rep)
            let ctx = CGContext(data:nil,width:344,height:473,bitsPerComponent:8,bytesPerRow:0,
                space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            ctx.interpolationQuality = .high
            ctx.draw(rep.cgImage!,in:panel.bounds)
            CGImageDestinationAddImage(out,ctx.makeImage()!,[kCGImagePropertyGIFDictionary:
                [kCGImagePropertyGIFDelayTime:delay]] as CFDictionary)
        }
        frame(0,0,1,0.75)
        for i in 1...3 { frame(0,CGFloat(i)/3) }
        panel.toggle.performClick(nil)
        for i in 1...11 { frame(CGFloat(i)/11, max(0,1-CGFloat(i)/6), 0.7+0.3*cos(CGFloat(i))) }
        frame(1,0,1,0.85)
        panel.codingMode.performClick(nil)
        for i in 0..<23 { frame(1,0,0.5+0.5*cos(CGFloat(i)*2*CGFloat.pi/22),0.11) }
        panel.toggle.performClick(nil)
        for i in 1...7 { frame(1-CGFloat(i)/7) }
        panel.displayMode.performClick(nil)
        frame(0)
        precondition(CGImageDestinationFinalize(out))
    }
    func runTests() {
        precondition(Language.system.resolved(["zh-Hans-CN"]) == .chinese)
        precondition(Language.system.resolved(["en-US","zh-Hans"]) == .english)
        precondition(Language.system.resolved(["zh-Hant-TW"]) == .chinese)
        precondition(Language.system.resolved(["de-DE"]) == .english)
        precondition(Language.system.resolved(["fr-FR", "zh-CN"]) == .chinese)
        precondition(Language.english.resolved(["zh-Hans"]) == .english)
        let now = Date(timeIntervalSince1970:100)
        precondition(Self.remainingSession(arguments:["--resume-until","160"],now:now) == 60)
        for end in ["100", "0", "NaN", "invalid", "604901"] {
            precondition(Self.remainingSession(arguments:["--resume-until",end],now:now) == nil)
        }
        showWhenReady()
        DispatchQueue.main.asyncAfter(deadline:.now()+0.4) {
            let p = self.panel
            self.checkPower(0)
            p.appearance = NSAppearance(named:.aqua)
            func select(_ language:Language) {
                p.languageMenu.selectItem(at:Language.allCases.firstIndex(of:language)!)
                p.selectLanguage()
                precondition(Language.saved == language && p.language == language.resolved())
            }
            p.displayMode.performClick(nil)
            self.start(30)
            p.toggle.performClick(nil)
            p.field.stringValue = ""
            select(.chinese)
            self.snapshot("zh-off")
            if CommandLine.arguments.contains("--demo") { self.demo("zh-demo") }
            select(.english)
            self.snapshot("en-off")
            if CommandLine.arguments.contains("--demo") { self.demo("en-demo") }
            p.appearance = NSAppearance(named:.darkAqua)
            p.buttons[1].performClick(nil)
            precondition(self.lease.remaining == 1800)
            self.checkPower(1)
            let deadline = self.lease.deadline
            self.snapshot("en-on")
            select(.chinese)
            precondition(p.language == .chinese)
            self.snapshot("zh-on")
            p.codingMode.performClick(nil)
            print("mode", self.lease.mode, "visible",p.window?.isVisible as Any, "timer",p.toggle.animating, "reduced",NSWorkspace.shared.accessibilityDisplayShouldReduceMotion); fflush(stdout)
            precondition(self.lease.mode == .coding && p.toggle.animating == !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
            self.checkPower(1)
            self.snapshot("zh-coding")
            select(.english)
            self.snapshot("en-coding")
            p.displayMode.performClick(nil)
            self.checkPower(1)
            select(.system)
            self.snapshot("system")
            precondition(self.lease.deadline == deadline)
            self.checkPower(1)
            select(.english)
            p.buttons[4].performClick(nil)
            precondition(self.lease.active && self.lease.deadline == nil)
            self.checkPower(1)
            p.field.stringValue = "0"
            p.custom()
            precondition(p.editingError && self.lease.deadline == nil)
            self.snapshot("invalid")
            p.field.stringValue = "４５"
            p.buttons[5].performClick(nil)
            precondition(self.lease.remaining == 2700)
            self.checkPower(1)
            p.toggle.performClick(nil)
            self.checkPower(0)
            p.toggle.performClick(nil)
            self.checkPower(1)
            p.codingMode.performClick(nil)
            p.buttons[6].performClick(nil)
            precondition(self.lease.remaining == 28800)
            self.checkPower(1)
            try! self.lease.start(seconds:2)
            self.scheduleDeadline()
            self.refresh()
            self.checkPower(1)
            self.snapshot("ending")
            self.closePanel()
            DispatchQueue.main.asyncAfter(deadline:.now()+2.5) {
                self.checkPower(0)
                precondition(!self.lease.active && !p.lit && !p.toggle.animating && p.window?.isVisible != true)
                print("Timing, switches and presets passed")
                p.displayMode.performClick(nil)
                self.start(0)
                self.checkPower(1)
                NSApp.terminate(nil)
            }
        }
    }
}
