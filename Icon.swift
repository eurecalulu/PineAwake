import Cocoa

@main
struct Icon {
    static func main() throws {
        for size in [16,32,128,256,512] {
            for s in [1,2] {
                let px = size*s
                let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:px,pixelsHigh:px,
                    bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,
                    bytesPerRow:0,bitsPerPixel:0)!
                NSGraphicsContext.saveGraphicsState()
                let ctx = NSGraphicsContext(bitmapImageRep:bitmap)!
                NSGraphicsContext.current = ctx
                ctx.cgContext.translateBy(x:0,y:CGFloat(px))
                ctx.cgContext.scaleBy(x:CGFloat(px)/128,y:-CGFloat(px)/128)
                let rect = CGRect(x:10,y:10,width:108,height:108)
                let path = NSBezierPath(roundedRect:rect,xRadius:25,yRadius:25)
                NSGraphicsContext.saveGraphicsState()
                let shadow = NSShadow()
                shadow.shadowColor = ink(0x000000,0.28)
                shadow.shadowBlurRadius = CGFloat(px)/30
                shadow.shadowOffset = CGSize(width:0,height:-CGFloat(px)/60)
                shadow.set()
                ink(0x203968).setFill()
                path.fill()
                NSGraphicsContext.restoreGraphicsState()
                path.addClip()
                NSGradient(starting:ink(0x0a203f),ending:ink(0x298e98))!.draw(in:rect,angle:80)
                Winter.glow(65,68,52,ink(0x68eaca,0.42))
                ink(0xe4f7ff).setFill()
                NSBezierPath(ovalIn:CGRect(x:-15,y:99,width:158,height:50)).fill()
                Winter.tree(64,27,lit:true)
                Winter.star(30,49,5,ink(0xffffff))
                Winter.star(95,37,4,ink(0xffffff))
                Winter.dot(89,58,2,ink(0xffffff))
                Winter.dot(37,72,1.6,ink(0xffffff))
                NSGraphicsContext.restoreGraphicsState()
                let name = "build/Tree.iconset/icon_\(size)x\(size)\(s == 2 ? "@2x" : "").png"
                try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:name))
            }
        }
    }
}
