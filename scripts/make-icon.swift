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

    // Background: deep sea to teal.
    let bg = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(0x0B2F37), rgb(0x1B7F7E)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 120, y: 0), end: CGPoint(x: 900, y: 1024), options: [])

    // Soft glow behind the glass.
    let glow = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(0x7FE3D3, 0.35), rgb(0x7FE3D3, 0)] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(glow, startCenter: CGPoint(x: 512, y: 600), startRadius: 0, endCenter: CGPoint(x: 512, y: 600), endRadius: 460, options: [])

    // Tumbler outline: slightly tapered with a rounded base.
    let topY: CGFloat = 230, bottomY: CGFloat = 806
    let topHalf: CGFloat = 238, bottomHalf: CGFloat = 196, r: CGFloat = 64
    let glass = CGMutablePath()
    glass.move(to: CGPoint(x: 512 - topHalf, y: topY))
    glass.addLine(to: CGPoint(x: 512 - bottomHalf, y: bottomY - r))
    glass.addQuadCurve(to: CGPoint(x: 512 - bottomHalf + r, y: bottomY), control: CGPoint(x: 512 - bottomHalf + 4, y: bottomY))
    glass.addLine(to: CGPoint(x: 512 + bottomHalf - r, y: bottomY))
    glass.addQuadCurve(to: CGPoint(x: 512 + bottomHalf, y: bottomY - r), control: CGPoint(x: 512 + bottomHalf - 4, y: bottomY))
    glass.addLine(to: CGPoint(x: 512 + topHalf, y: topY))

    // Liquid: a low, wavy fill clipped to the glass.
    ctx.saveGState()
    let inner = glass.mutableCopy()!
    inner.closeSubpath()
    ctx.addPath(inner)
    ctx.clip()
    let level: CGFloat = 640
    let wave = CGMutablePath()
    wave.move(to: CGPoint(x: 200, y: level))
    var x: CGFloat = 200
    while x <= 830 {
        wave.addLine(to: CGPoint(x: x, y: level + sin((x - 200) / 630 * .pi * 2.2) * 18))
        x += 6
    }
    wave.addLine(to: CGPoint(x: 830, y: 900))
    wave.addLine(to: CGPoint(x: 200, y: 900))
    wave.closeSubpath()
    ctx.addPath(wave)
    let liquid = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [rgb(0xA8F0E2), rgb(0x55C9B6)] as CFArray, locations: [0, 1])!
    ctx.clip()
    ctx.drawLinearGradient(liquid, start: CGPoint(x: 0, y: level - 20), end: CGPoint(x: 0, y: bottomY), options: [])
    ctx.restoreGState()

    // Glass stroke.
    ctx.addPath(glass)
    ctx.setStrokeColor(rgb(0xFFFFFF))
    ctx.setLineWidth(40)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.strokePath()

    // Three calendar dots above the rim: dry, light, dry.
    let dots: [(CGFloat, UInt32)] = [(420, 0x7FE3D3), (512, 0xF4C95D), (604, 0x7FE3D3)]
    for (cx, color) in dots {
        ctx.setFillColor(rgb(color))
        ctx.fillEllipse(in: CGRect(x: cx - 30, y: 128, width: 60, height: 60))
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
