// PortBar 앱 아이콘(1024×1024 PNG)을 그린다.
// 사용: swift scripts/make-portbar-icon.swift <출력.png>
import AppKit

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon_1024.png"
let size: CGFloat = 1024

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

// macOS 아이콘 격자: 1024 캔버스 안에 824×824 본체, 모서리 반경 약 185, 아래로 떨어지는 그림자.
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let shape = CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor.black.withAlphaComponent(0.35).cgColor)
ctx.addPath(shape)
ctx.setFillColor(NSColor.black.cgColor)
ctx.fillPath()
ctx.restoreGState()

// 배경: 위는 밝은 남색, 아래는 짙은 남색.
ctx.saveGState()
ctx.addPath(shape)
ctx.clip()
let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: [NSColor(srgbRed: 0.20, green: 0.36, blue: 0.80, alpha: 1).cgColor,
                             NSColor(srgbRed: 0.07, green: 0.12, blue: 0.33, alpha: 1).cgColor] as CFArray,
                    locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: body.maxY), end: CGPoint(x: 0, y: body.minY), options: [])

// 위쪽 은은한 광택
let gloss = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                       colors: [NSColor.white.withAlphaComponent(0.14).cgColor,
                                NSColor.white.withAlphaComponent(0).cgColor] as CFArray,
                       locations: [0, 1])!
ctx.drawLinearGradient(gloss, start: CGPoint(x: 0, y: body.maxY), end: CGPoint(x: 0, y: body.midY), options: [])
ctx.restoreGState()

// 서버 랙 심볼 (메뉴바 아이콘과 같은 server.rack)
let config = NSImage.SymbolConfiguration(pointSize: 430, weight: .regular)
    .applying(.init(paletteColors: [.white]))
if let symbol = NSImage(systemSymbolName: "server.rack", accessibilityDescription: nil)?
    .withSymbolConfiguration(config) {
    let s = symbol.size
    let rect = CGRect(x: (size - s.width) / 2, y: (size - s.height) / 2 + 10, width: s.width, height: s.height)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -6), blur: 14, color: NSColor.black.withAlphaComponent(0.3).cgColor)
    symbol.draw(in: rect)
    ctx.restoreGState()
}

// 오른쪽 아래: "실행 중"을 뜻하는 초록 점
// 점 둘레는 배경 그라데이션을 다시 그려 심볼을 파낸 것처럼 보이게 한다.
let dot = CGRect(x: 660, y: 240, width: 150, height: 150)
ctx.saveGState()
ctx.addEllipse(in: dot.insetBy(dx: -24, dy: -24))
ctx.clip()
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: body.maxY), end: CGPoint(x: 0, y: body.minY), options: [])
ctx.drawLinearGradient(gloss, start: CGPoint(x: 0, y: body.maxY), end: CGPoint(x: 0, y: body.midY), options: [])
ctx.restoreGState()
ctx.setFillColor(NSColor(srgbRed: 0.20, green: 0.84, blue: 0.42, alpha: 1).cgColor)
ctx.fillEllipse(in: dot)

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
