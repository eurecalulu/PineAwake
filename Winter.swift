import Cocoa

func ink(_ rgb: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: alpha)
}

enum Winter {
    typealias P = CGPoint
    static func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: NSColor) {
        color.setFill()
        NSBezierPath(ovalIn: CGRect(x: x-r, y: y-r, width: r*2, height: r*2)).fill()
    }
    static func glow(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ color: NSColor) {
        NSGradient(starting: color, ending: color.withAlphaComponent(0))!
            .draw(fromCenter: P(x:x, y:y), radius: 0, toCenter: P(x:x, y:y), radius: radius, options: [])
    }
    static func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: NSColor) {
        let shape = NSBezierPath()
        for i in 0..<10 {
            let a = CGFloat(i) * .pi / 5
            let l = i.isMultiple(of: 2) ? r : r * 0.5
            let p = P(x:x+l*sin(a), y:y-l*cos(a))
            if i == 0 { shape.move(to:p) } else { shape.line(to:p) }
        }
        shape.close()
        color.setFill()
        shape.fill()
    }
    static func tier(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: NSColor) {
        let p = NSBezierPath()
        p.move(to:P(x:x-2,y:y+2))
        p.curve(to:P(x:x+2,y:y+2), controlPoint1:P(x:x-1,y:y), controlPoint2:P(x:x+1,y:y))
        p.curve(to:P(x:x+w,y:y+h*0.78), controlPoint1:P(x:x+w*0.45,y:y+h*0.44), controlPoint2:P(x:x+w*0.72,y:y+h*0.6))
        p.curve(to:P(x:x-w,y:y+h*0.78), controlPoint1:P(x:x+w*1.28,y:y+h*1.07), controlPoint2:P(x:x-w*1.28,y:y+h*1.07))
        p.curve(to:P(x:x-2,y:y+2), controlPoint1:P(x:x-w*0.72,y:y+h*0.6), controlPoint2:P(x:x-w*0.45,y:y+h*0.44))
        color.setFill()
        p.fill()
    }
    // Coordinates use a top-left origin, in points.
    static func tree(_ x: CGFloat, _ y: CGFloat, lit: Bool) {
        pine(x,y,level:lit ? 1 : 0, coding:false, ending:false, pulse:1, hover:0)
    }
    static func pine(_ x:CGFloat, _ y:CGFloat, level:CGFloat, coding:Bool, ending:Bool, pulse:CGFloat, hover:CGFloat) {
        let cold = [0x589eaa,0x397f92,0x25516b]
        let warm = coding ? [0x8878ee,0x5259c9,0x344091] : [0x25bc94,0x109675,0x08705e]
        let starLevel = min(1,level*5)
        ink(0x594447).setFill()
        NSBezierPath(roundedRect: CGRect(x:x-4,y:y+60,width:8,height:17), xRadius:2, yRadius:2).fill()
        for i in (0...2).reversed() {
            let yy = y + CGFloat(i)*15
            let w = CGFloat(16 + i*7)
            let h = CGFloat(31 + i*5)
            tier(x, yy, w, h, ink(cold[i]).blended(withFraction:level, of:ink(warm[i]))!)
            tier(x, yy-1, w*0.70, h*0.67, ink(0xe4fbff,0.95-level*0.07))
        }
        if level > 0 {
            let bulbs: [(CGFloat, CGFloat, Int)] = [
                (-6,21,0xff605e),(7,23,0xffdf66),(-12,38,0xffd65b),(2,41,0xff625e),(14,37,0xffd65b),
                (-20,55,0xff695e),(-9,60,0xffe473),(6,60,0xffce49),(19,55,0xff6457)]
            for (i,b) in bulbs.enumerated() {
                let (dx,dy,base) = b
                let c = ending ? 0xffbd40 : coding ? [0x66f5ff,0xe59eff,0x8cceff][i%3] : base
                let progress = max(0, min(1,(level-0.14-CGFloat(i)*0.085)*5.7))
                let brightness = progress * (coding || ending ? 0.48+0.52*pulse : 1)
                guard progress > 0 else { continue }
                glow(x+dx,y+dy,6+brightness*3,ink(c,0.85*brightness))
                dot(x+dx,y+dy,2.55,ink(c,brightness))
                dot(x+dx-0.55,y+dy-0.6,0.85,ink(0xffffff,0.95*brightness))
            }
        }
        let cool = coding && !ending
        let halo = max(hover*0.65,starLevel*(0.35+0.65*pulse))
        if halo > 0 { glow(x,y,18+halo*9,ink(cool ? 0xa9bbff : 0xffbd36,halo*0.88)) }
        let color = ink(0xe8f9ff).blended(withFraction:max(hover*0.5,starLevel),of:ink(cool ? 0xbdfaff : 0xffdf68))!
        star(x,y,9+halo*1.5,color)
    }
    static func menuImage(active: Bool) -> NSImage {
        let image = NSImage(size:NSSize(width:20,height:20),flipped:true) { _ in
            let p = NSBezierPath()
            let points: [P] = [.init(x:10,y:1.5),.init(x:5.6,y:7.4),.init(x:7.6,y:7.4),
                .init(x:4.2,y:11.5),.init(x:6.4,y:11.5),.init(x:3,y:15.6),.init(x:17,y:15.6),
                .init(x:13.6,y:11.5),.init(x:15.8,y:11.5),.init(x:12.4,y:7.4),.init(x:14.4,y:7.4)]
            p.move(to:points[0])
            for point in points.dropFirst() { p.line(to:point) }
            p.close()
            p.lineWidth = 1.45
            p.lineJoinStyle = .round
            NSColor.black.set()
            if active { p.fill(); star(16.8,4,2.7,.black); star(3.6,5.2,1.8,.black) }
            p.stroke()
            NSBezierPath(roundedRect:CGRect(x:8.8,y:15,width:2.4,height:4),xRadius:0.8,yRadius:0.8).fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
