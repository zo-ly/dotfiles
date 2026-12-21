// Turn the avatar (avatar.png, liangyu's qunli avatar) into a macOS-style icon: rounded square, margin, soft shadow.
// Usage: swift icon.swift <avatar> <output png> (1024×1024; install.sh scales it into an icns)
import AppKit

let args = CommandLine.arguments
let avatar = NSImage(contentsOfFile: args[1])!
let size: CGFloat = 1024
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()
NSGraphicsContext.current?.imageInterpolation = .high

// macOS icon grid: 824 content, 100 margin, ~185 corner radius
let rect = NSRect(x: 100, y: 100, width: 824, height: 824)
let path = NSBezierPath(roundedRect: rect, xRadius: 185, yRadius: 185)

NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.25)
shadow.shadowOffset = NSSize(width: 0, height: -10)
shadow.shadowBlurRadius = 24
shadow.set()
NSColor.white.setFill()
path.fill()
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.saveGraphicsState()
path.addClip()
avatar.draw(in: rect)
NSGraphicsContext.restoreGraphicsState()

img.unlockFocus()

let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[2]))
