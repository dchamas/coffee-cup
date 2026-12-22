import Cocoa

let size = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

func rgb(_ hex: Int, _ a: CGFloat = 1) -> NSColor {
    NSColor(deviceRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: a)
}

// Background tile
let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
NSGradient(starting: rgb(0x3A2216), ending: rgb(0x9A5F35))!.draw(in: tile, angle: 90)

let shift = NSAffineTransform()
shift.translateX(by: 10, yBy: -10)
shift.concat()

let cream = rgb(0xFFF3E0)
cream.set()

// Handle
let handle = NSBezierPath(ovalIn: NSRect(x: 600, y: 425, width: 150, height: 150))
handle.lineWidth = 40
handle.stroke()

// Cup body
let cup = NSBezierPath()
cup.move(to: NSPoint(x: 330, y: 610))
cup.line(to: NSPoint(x: 670, y: 610))
cup.appendArc(from: NSPoint(x: 670, y: 350), to: NSPoint(x: 330, y: 350), radius: 120)
cup.appendArc(from: NSPoint(x: 330, y: 350), to: NSPoint(x: 330, y: 610), radius: 120)
cup.close()
cup.fill()

// Saucer
NSBezierPath(roundedRect: NSRect(x: 270, y: 280, width: 460, height: 38), xRadius: 19, yRadius: 19).fill()

// Steam
rgb(0xFFF3E0, 0.85).set()
for x in [410.0, 500.0, 590.0] {
    let s = NSBezierPath()
    s.lineWidth = 28
    s.lineCapStyle = .round
    s.move(to: NSPoint(x: x, y: 665))
    s.curve(to: NSPoint(x: x, y: 800), controlPoint1: NSPoint(x: x + 50, y: 705), controlPoint2: NSPoint(x: x - 50, y: 760))
    s.stroke()
}

NSGraphicsContext.current?.flushGraphics()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
