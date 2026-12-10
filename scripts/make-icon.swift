// Draws the Pourless app icon and in-app logo with Core Graphics.
// Usage: swift scripts/make-icon.swift <output-dir>
// Writes AppIcon.png (1024 px, opaque) and Logo.png (512 px, rounded, transparent corners).

import AppKit
import CoreGraphics
import Foundation

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

func drawIcon(size: Int, rounded: Bool) -> CGImage {
    let s = CGFloat(size)
    let ctx = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    // Work in a 1024-point space with the origin at the top left.
    ctx.translateBy(x: 0, y: s)
    ctx.scaleBy(x: s / 1024, y: -s / 1024)

    if rounded {
        let clip = CGPath(roundedRect: CGRect(x: 0, y: 0, width: 1024, height: 1024), cornerWidth: 230, cornerHeight: 230, transform: nil)
        ctx.addPath(clip)
        ctx.clip()
    }

    // Background: forest green, a touch lighter at the top left.
    let bg = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(0x356A5C), rgb(0x284F44)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 1024, y: 1024), options: [])

    // A three-by-three calendar of days: mostly dry, one light day, one
    // heavier day, and today (bottom right) still open.
    let cream: UInt32 = 0xF3EBD8, amber: UInt32 = 0xEDC66A, terracotta: UInt32 = 0xE08A55
    let centers: [CGFloat] = [304, 512, 720]
    let radius: CGFloat = 88
    for (row, cy) in centers.enumerated() {
        for (col, cx) in centers.enumerated() {
            let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
            switch (row, col) {
            case (2, 2):
                let line: CGFloat = 38
                ctx.setStrokeColor(rgb(cream))
                ctx.setLineWidth(line)
                ctx.strokeEllipse(in: rect.insetBy(dx: line / 2, dy: line / 2))
            case (0, 2):
                ctx.setFillColor(rgb(terracotta))
                ctx.fillEllipse(in: rect)
            case (1, 1):
                ctx.setFillColor(rgb(amber))
                ctx.fillEllipse(in: rect)
            default:
                ctx.setFillColor(rgb(cream))
                ctx.fillEllipse(in: rect)
            }
        }
    }
    return ctx.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) {
    let rep = NSBitmapImageRep(cgImage: image)
    let data = rep.representation(using: .png, properties: [:])!
    try! data.write(to: url)
    print("wrote \(url.path)")
}

let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
writePNG(drawIcon(size: 1024, rounded: false), to: out.appendingPathComponent("AppIcon.png"))
writePNG(drawIcon(size: 512, rounded: true), to: out.appendingPathComponent("Logo.png"))
