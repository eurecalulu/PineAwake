import Cocoa

final class TreeButton: NSButton {
    override var isFlipped: Bool { true }
    private var visible = false
    private var hovered = false
    private var active = false
    private var coding = false
    private var ending = false
    private var level: CGFloat = 0
    private var hover: CGFloat = 0
    private var pulse: CGFloat = 1
    private var lastFrame: TimeInterval = 0
    private var starUntil: TimeInterval = 0
    private var timer: Timer?
    var animating: Bool { timer != nil }
    private var status = ""
    private var instruction = ""
    private var reduced: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private lazy var snow = landscape(0)
    private lazy var lights = landscape(1)
    private lazy var violet = landscape(2)

    override func resetCursorRects() {
        addCursorRect(bounds, cursor:.pointingHand)
    }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.filter { $0.owner as? TreeButton === self }.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect:.zero,options:[.mouseEnteredAndExited,.activeAlways,.inVisibleRect],owner:self))
    }
    override func mouseEntered(with event:NSEvent) { hovered = true; animate() }
    override func mouseExited(with event:NSEvent) { hovered = false; animate() }

    func setVisible(_ show:Bool) {
        visible = show
        if !show { hovered = false; starUntil = 0 }
        animate()
    }
    func update(active:Bool, mode:WakeMode, ending:Bool, status:String, instruction:String) {
        let changed = self.active != active || self.coding != (mode == .coding) || self.ending != ending
        if active && !self.active && visible { starUntil = now + 1.5 }
        self.active = active
        self.coding = mode == .coding
        self.ending = ending
        self.status = status
        self.instruction = instruction
        setAccessibilityLabel(status + ", " + instruction)
        needsDisplay = true
        if changed { animate() }
    }
    private func animate() {
        timer?.invalidate()
        timer = nil
        if !visible || reduced {
            level = active ? 1 : 0
            hover = hovered ? 1 : 0
            pulse = 1
            needsDisplay = true
            return
        }
        lastFrame = now
        tick()
    }
    private func tick() {
        let t = now
        let delta = min(0.1, t-lastFrame)
        lastFrame = t
        level = active ? min(1,level+delta/0.84) : max(0,level-delta/0.55)
        hover = hovered ? min(1,hover+delta/0.18) : max(0,hover-delta/0.18)
        let transition = level != (active ? 1 : 0) || hover != (hovered ? 1 : 0)
        let shimmer = active && (coding || ending || t < starUntil)
        let period = ending ? 2.1 : coding ? 3.4 : 0.64
        pulse = shimmer ? 0.5 + cos((t-starUntil)*2*CGFloat.pi/period)*0.5 : 1
        needsDisplay = true
        let interval: TimeInterval = transition || (shimmer && t < starUntil) ? 1/30.0 : 1/12.0
        if timer?.timeInterval == interval && (transition || shimmer) && !reduced { return }
        timer?.invalidate()
        timer = nil
        guard visible && (transition || shimmer) && !reduced else { return }
        let ticker = Timer(timeInterval:interval,repeats:true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(ticker, forMode:.common)
        timer = ticker
    }

    // Cache the static scenery so only the tree needs to be redrawn during a pulse.
    private func landscape(_ variant:Int) -> NSImage {
        NSImage(size:NSSize(width:344,height:216),flipped:true) { rect in
            NSGradient(starting:ink([0x101d3d,0x072c41,0x16153f][variant]),
                ending:ink([0x699bc4,0x30b69e,0x8272da][variant]))!.draw(in:rect,angle:90)
            Winter.glow(172,95,130,ink([0x82d7fa,0x8bffdb,0xbba6ff][variant],0.4))
            for i in 1...76 {
                let x = CGFloat((i*83+11)%344)
                let y = CGFloat((i*i*17+i*23+39)%129)
                Winter.dot(x,y,CGFloat(i%5+2)/5,ink(0xe8ffff,0.68))
            }
            for (x,y) in [(91,36),(215,61),(53,79),(249,22),(311,68),(116,94),(30,27)] {
                Winter.star(CGFloat(x),CGFloat(y),3.3,ink(0xfff1c6))
            }
            Winter.glow(286,42,34,ink(0xffefbc,0.22))
            let moon = NSBezierPath()
            moon.move(to:.init(x:290,y:27))
            moon.curve(to:.init(x:300,y:51),controlPoint1:.init(x:265,y:30),controlPoint2:.init(x:277,y:66))
            moon.curve(to:.init(x:290,y:27),controlPoint1:.init(x:289,y:52),controlPoint2:.init(x:282,y:37))
            ink(0xffefc5).setFill()
            moon.fill()
            for i in 0...21 {
                let x = CGFloat(i*17-4)
                let h = CGFloat(25+(i*i*23+19)%48)
                Winter.tier(x,137-h,h*0.34,h,ink(0x132c51,0.39))
            }
            for (x,h) in [(6,80),(38,56),(95,42),(263,55),(311,48),(343,86)] {
                Winter.tier(CGFloat(x),CGFloat(147-h),CGFloat(h)*0.33,CGFloat(h),ink(0x103153,0.85))
            }
            ink(0xbcd8ea).setFill()
            NSBezierPath(ovalIn:CGRect(x:-161,y:119,width:382,height:110)).fill()
            NSBezierPath(ovalIn:CGRect(x:169,y:119,width:320,height:110)).fill()
            ink(0xe8f5fc).setFill()
            NSBezierPath(ovalIn:CGRect(x:-101,y:133,width:546,height:205)).fill()
            ink(0x7cabca,0.44).setFill()
            NSBezierPath(ovalIn:CGRect(x:128,y:141,width:88,height:9)).fill()
            return true
        }
    }

    override func draw(_ dirtyRect:NSRect) {
        snow.draw(in:bounds,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        if level > 0 {
            (coding ? violet : lights).draw(in:bounds,from:.zero,operation:.sourceOver,
                                            fraction:level,respectFlipped:true,hints:nil)
        }
        NSGraphicsContext.saveGraphicsState()
        let ctx = NSGraphicsContext.current!.cgContext
        let zoom = (reduced ? 1.43 : 1.43 + 0.076*hover - (isHighlighted ? 0.06 : 0))
        ctx.translateBy(x:172,y:145)
        ctx.scaleBy(x:zoom,y:zoom)
        Winter.pine(0,-77,level:level,coding:coding,ending:ending,pulse:pulse,hover:hover)
        NSGraphicsContext.restoreGraphicsState()
        func center(_ text:String, y:CGFloat, font:NSFont, color:NSColor) {
            let label = NSAttributedString(string:text,attributes:[.font:font,.foregroundColor:color])
            label.draw(at:NSPoint(x:round((bounds.width-label.size().width)/2),y:y))
        }
        center(status,y:152,font:.monospacedDigitSystemFont(ofSize:20,weight:.semibold),color:ink(0x122f4b))
        center(instruction,y:182,font:.systemFont(ofSize:12.5,weight:.medium),color:ink(0x385978))
    }
    #if TEST
    func preview(_ progress:CGFloat, hover:CGFloat = 0, pulse:CGFloat = 1) {
        level = progress
        self.hover = hover
        self.pulse = pulse
        needsDisplay = true
    }
    #endif
}
