import AppKit

enum DriveIcon {
    static func makeTemplateImage() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)

        image.lockFocus()
        NSColor.black.setStroke()
        NSColor.black.setFill()

        let body = NSBezierPath(
            roundedRect: NSRect(x: 3.25, y: 4.5, width: 11.5, height: 9),
            xRadius: 2,
            yRadius: 2
        )
        body.lineWidth = 1.6
        body.stroke()

        let baseLine = NSBezierPath()
        baseLine.lineWidth = 1.3
        baseLine.move(to: NSPoint(x: 5.4, y: 7.1))
        baseLine.line(to: NSPoint(x: 12.6, y: 7.1))
        baseLine.stroke()

        let indicator = NSBezierPath(ovalIn: NSRect(x: 11.6, y: 5.55, width: 1.6, height: 1.6))
        indicator.fill()

        image.unlockFocus()
        image.isTemplate = true
        return image
    }
}
