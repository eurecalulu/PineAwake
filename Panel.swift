import Cocoa

final class Choice: NSButton {
    var primary = false
    var coding = false
    var selected = false { didSet { needsDisplay = true } }
    private var hovered = false { didSet { needsDisplay = true } }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.filter { $0.owner as? Choice === self }.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect:.zero,options:[.mouseEnteredAndExited,.activeAlways,.inVisibleRect],owner:self))
    }
    override func mouseEntered(with event:NSEvent) { hovered = true }
    override func mouseExited(with event:NSEvent) { hovered = false }
    override func draw(_ dirtyRect:NSRect) {
        let rect = bounds.insetBy(dx:0.5,dy:0.5)
        let path = NSBezierPath(roundedRect:rect,xRadius:9,yRadius:9)
        let accent = ink(coding ? 0x6051bb : 0x087869)
        let highlighted = cell?.isHighlighted == true
        let solid = primary || selected
        let bg = solid ? (accent.shadow(withLevel: highlighted ? 0.25 : hovered ? 0.1 : 0) ?? accent)
            : NSColor.labelColor.withAlphaComponent(highlighted ? 0.16 : hovered ? 0.1 : 0.055)
        bg.setFill()
        path.fill()
        let text = NSAttributedString(string:title,attributes:[
            .font:NSFont.systemFont(ofSize:13,weight:.medium),
            .foregroundColor:solid ? NSColor.white : NSColor.labelColor])
        let s = text.size()
        text.draw(at:NSPoint(x:round((bounds.width-s.width)/2),y:round((bounds.height-s.height)/2)))
    }
}

final class Panel: NSView, NSTextFieldDelegate {
    override var isFlipped: Bool { true }
    var lit = false { didSet { if oldValue != lit { needsDisplay = true } } }
    let toggle = TreeButton(frame:NSRect(x:0,y:0,width:344,height:216))
    let displayMode = Choice(frame:NSRect(x:18,y:230,width:149,height:34))
    let codingMode = Choice(frame:NSRect(x:177,y:230,width:149,height:34))
    var onMode: (WakeMode) -> Void = { _ in }
    let field = NSTextField()
    var hint = NSTextField()
    var buttons = [Choice]()
    var onToggle: () -> Void = {}
    var onStart: (Int) -> Void = { _ in }
    var onQuit: () -> Void = {}
    var editingError = false
    let languageMenu = NSPopUpButton()
    var onLanguage: () -> Void = {}
    private(set) var language = Language.saved.resolved()
    private var detail = NSTextField()
    private var durationTitle = NSTextField()
    private var unit = NSTextField()
    private var tip = NSTextField()
    private let quit = NSButton()

    override func draw(_ dirtyRect:NSRect) {
        NSColor.windowBackgroundColor.setFill()
        bounds.fill()
        NSColor.separatorColor.setFill()
        NSRect(x:18,y:430,width:308,height:1).fill()
    }

    @discardableResult
    private func label(_ text:String, _ x:Int, _ y:Int, _ width:Int, _ size:CGFloat,
                       _ weight:NSFont.Weight, _ color:NSColor) -> NSTextField {
        let l = NSTextField(labelWithString:text)
        l.font = .systemFont(ofSize:size,weight:weight)
        l.textColor = color
        l.frame = NSRect(x:x,y:y,width:width,height:Int(size)+10)
        addSubview(l)
        return l
    }

    private func choice(_ x:Int,_ y:Int,_ w:Int,_ minutes:Int) {
        let b = Choice(frame:NSRect(x:x,y:y,width:w,height:34))
        b.tag = minutes
        b.isBordered = false
        b.primary = minutes < 0
        b.target = self
        b.action = #selector(pick(_:))
        addSubview(b)
        buttons.append(b)
    }

    init() {
        super.init(frame:NSRect(x:0,y:0,width:344,height:473))
        toggle.isBordered = false
        toggle.title = ""
        toggle.target = self
        toggle.action = #selector(didToggle)
        addSubview(toggle)
        for b in [displayMode,codingMode] {
            b.isBordered = false
            b.target = self
            b.action = #selector(selectMode(_:))
            addSubview(b)
        }
        codingMode.coding = true
        detail = label("",10,271,324,12,.regular,.secondaryLabelColor)
        detail.alignment = .center
        durationTitle = label("",17,301,90,14,.semibold,.labelColor)
        hint = label("",109,303,218,12,.regular,.secondaryLabelColor)
        hint.alignment = .right
        for (i,m) in [15,30,60,120].enumerated() {
            choice(18+i*63,330,56,m)
        }
        choice(18,377,100,0)
        choice(255,377,71,-1)
        choice(270,330,56,480)
        field.frame = NSRect(x:137,y:379,width:72,height:30)
        field.bezelStyle = .roundedBezel
        field.alignment = .center
        field.font = .monospacedDigitSystemFont(ofSize:14,weight:.regular)
        field.focusRingType = .default
        field.delegate = self
        field.target = self
        field.action = #selector(custom)
        addSubview(field)
        unit = label("",212,385,38,13,.regular,.secondaryLabelColor)
        languageMenu.frame = NSRect(x:12,y:438,width:111,height:27)
        languageMenu.font = .systemFont(ofSize:12)
        languageMenu.isBordered = false
        languageMenu.addItems(withTitles:["System", "简体中文", "English"])
        languageMenu.item(at:0)?.image = NSImage(systemSymbolName:"globe",accessibilityDescription:nil)
        languageMenu.target = self
        languageMenu.action = #selector(selectLanguage)
        addSubview(languageMenu)
        tip = label("",123,444,165,12,.regular,.secondaryLabelColor)
        tip.alignment = .center
        quit.target = self
        quit.action = #selector(didQuit)
        quit.isBordered = false
        quit.frame = NSRect(x:288,y:439,width:44,height:25)
        quit.font = .systemFont(ofSize:12)
        quit.contentTintColor = .secondaryLabelColor
        quit.keyEquivalent = "q"
        quit.keyEquivalentModifierMask = .command
        addSubview(quit)
        localize()
    }
    required init?(coder:NSCoder) { fatalError() }

    @objc func selectLanguage() {
        let index = languageMenu.indexOfSelectedItem
        guard Language.allCases.indices.contains(index) else { return }
        Language.saved = Language.allCases[index]
        localize()
        onLanguage()
    }

    func localize() {
        language = Language.saved.resolved()
        let t = language.text
        languageMenu.item(at:0)?.title = t("跟随系统", "System")
        languageMenu.selectItem(at: Language.allCases.firstIndex(of: Language.saved) ?? 0)
        languageMenu.toolTip = t("界面语言", "Language")
        languageMenu.setAccessibilityLabel(languageMenu.toolTip)
        displayMode.title = t("☀  屏幕常亮", "☀  Display")
        codingMode.title = "‹/›  Vibe Coding"
        durationTitle.stringValue = t("时长", "Duration")
        buttons.last?.toolTip = t("8 小时 · 适合通宵任务", "8 hours for overnight work")
        field.placeholderString = t("自定义", "Custom")
        field.setAccessibilityLabel(t("自定义防睡眠时长，单位为分钟", "Custom duration in minutes"))
        field.toolTip = t("输入 1 至 10080 分钟，按回车开始", "Enter 1–10,080 minutes and press Return")
        unit.stringValue = t("分钟", "min")
        for b in buttons {
            if b.tag < 0 {
                b.title = t("开始", "Start")
                b.setAccessibilityLabel(t("按自定义分钟数开始", "Start custom timer"))
            } else {
                b.title = (b.tag == 0 ? "∞  " : "") + language.duration(b.tag)
                if language == .english && b.tag >= 60 { b.title = "\(b.tag/60) hr" }
                b.setAccessibilityLabel(b.tag == 0 ? t("持续防止睡眠", "Keep awake until turned off") :
                    t("保持唤醒", "Keep awake for ") + b.title)
            }
        }
        tip.stringValue = t("右键点小树快速开关", "Right-click to toggle")
        quit.title = t("退出", "Quit")
        quit.toolTip = t("停止并退出", "Stop and quit")
        updateHint()
    }

    @objc func selectMode(_ sender:Choice) { onMode(sender === codingMode ? .coding : .display) }
    @objc func didToggle() { onToggle() }
    @objc func didQuit() { onQuit() }
    @objc func pick(_ button:Choice) {
        if button.tag < 0 { custom() } else { onStart(button.tag) }
    }
    @objc func custom() {
        let input = field.stringValue.trimmingCharacters(in:.whitespacesAndNewlines)
            .applyingTransform(.fullwidthToHalfwidth, reverse:false) ?? ""
        guard let n = Int(input), (1...10080).contains(n) else {
            editingError = true
            updateHint()
            field.selectText(nil)
            return
        }
        field.stringValue = String(n)
        window?.makeFirstResponder(nil)
        onStart(n)
    }
    func controlTextDidChange(_ obj:Notification) {
        editingError = false
        updateHint()
    }
    func updateHint() {
        hint.textColor = editingError ? .systemRed : .secondaryLabelColor
        let t = language.text
        hint.stringValue = editingError ? t("请输入 1 至 10080 的整数", "Use whole minutes (1–10,080)")
            : (lit ? t("点选后重新计时", "Select to restart") : t("点选即开启", "Select to start"))
    }
    func refresh(_ lease:DisplayLease, minutes:Int) {
        lit = lease.active
        let t = language.text
        let coding = lease.mode == .coding
        displayMode.selected = !coding
        codingMode.selected = coding
        displayMode.setAccessibilityValue(!coding)
        codingMode.setAccessibilityValue(coding)
        detail.stringValue = coding ? t("允许屏幕自动熄灭，Mac 保持运行", "Display can sleep while your Mac stays awake")
            : t("屏幕保持点亮，Mac 不会因闲置睡眠", "Keep the display on and your Mac awake")
        let mode = coding ? "Vibe Coding" : t("屏幕常亮", "Display")
        let remaining = lease.remaining
        let ending = (remaining ?? Int.max) <= 60
        let status: String
        let instruction: String
        if let seconds = remaining {
            status = String(format:"%02d:%02d:%02d",seconds/3600,seconds/60%60,seconds%60)
        } else {
            status = lit ? t("不限时", "No time limit") : t("点击小树开启", "Click the tree to start")
        }
        if lit {
            let state = ending ? t("即将结束", "Ending soon") : (coding ? "Vibe Coding" : t("屏幕常亮中", "Display on"))
            instruction = state + t(" · 点击小树关闭", " · Click the tree to stop")
        } else {
            instruction = mode + " · " + language.duration(minutes)
        }
        toggle.update(active:lit, mode:lease.mode, ending:ending, status:status, instruction:instruction)
        updateHint()
        for b in buttons {
            b.coding = coding
            b.selected = lit && minutes == b.tag
        }
    }
}
