import AppKit
import CoreImage

enum ChuAppIcon {
    /// 统一应用图标（方案 A2：冰雾浅蓝白液态玻璃九宫格）
    static func image(size: CGFloat = 512) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()
        let rect = NSRect(origin: .zero, size: image.size)
        // 匹配 macOS Dock 标准图标可见区域与圆角比例
        let box = rect.insetBy(dx: size * 0.105, dy: size * 0.105)
        let path = NSBezierPath(roundedRect: box, xRadius: box.width * 0.225, yRadius: box.width * 0.225)

        // 冰雾浅蓝白液态玻璃底
        NSGradient(colors: [
            NSColor(srgbRed: 0.78, green: 0.91, blue: 1.00, alpha: 1),
            NSColor(srgbRed: 0.79, green: 0.85, blue: 0.99, alpha: 1),
            NSColor(srgbRed: 0.84, green: 0.82, blue: 0.99, alpha: 1)
        ])?.draw(in: path, angle: -55)

        // 顶部柔和玻璃反光
        NSGraphicsContext.saveGraphicsState()
        path.addClip()
        let topRect = NSRect(x: box.minX, y: box.midY, width: box.width, height: box.height * 0.55)
        NSGradient(colors: [
            NSColor.white.withAlphaComponent(0.42),
            NSColor.white.withAlphaComponent(0.08),
            NSColor.white.withAlphaComponent(0.0)
        ])?.draw(in: topRect, angle: -90)
        NSGraphicsContext.restoreGraphicsState()

        // 细腻玻璃内描边
        NSGraphicsContext.saveGraphicsState()
        path.addClip()
        NSColor.white.withAlphaComponent(0.75).setStroke()
        path.lineWidth = max(2, box.width * 0.013)
        path.stroke()
        NSGraphicsContext.restoreGraphicsState()

        // 9 颗立体渐变彩色玻璃方块（中心格为湛蓝渐变，保证浅底对比度）
        let tilePairs: [(NSColor, NSColor)] = [
            (NSColor(srgbRed: 0.30, green: 0.92, blue: 0.54, alpha: 1), NSColor(srgbRed: 0.10, green: 0.74, blue: 0.40, alpha: 1)),
            (NSColor(srgbRed: 0.36, green: 0.82, blue: 1.00, alpha: 1), NSColor(srgbRed: 0.10, green: 0.58, blue: 0.96, alpha: 1)),
            (NSColor(srgbRed: 1.00, green: 0.78, blue: 0.32, alpha: 1), NSColor(srgbRed: 0.98, green: 0.50, blue: 0.14, alpha: 1)),
            (NSColor(srgbRed: 1.00, green: 0.50, blue: 0.52, alpha: 1), NSColor(srgbRed: 0.92, green: 0.22, blue: 0.34, alpha: 1)),
            (NSColor(srgbRed: 0.42, green: 0.62, blue: 1.00, alpha: 1), NSColor(srgbRed: 0.26, green: 0.42, blue: 0.96, alpha: 1)),
            (NSColor(srgbRed: 1.00, green: 0.48, blue: 0.78, alpha: 1), NSColor(srgbRed: 0.86, green: 0.22, blue: 0.60, alpha: 1)),
            (NSColor(srgbRed: 0.80, green: 0.52, blue: 1.00, alpha: 1), NSColor(srgbRed: 0.58, green: 0.26, blue: 0.90, alpha: 1)),
            (NSColor(srgbRed: 0.30, green: 0.88, blue: 0.94, alpha: 1), NSColor(srgbRed: 0.10, green: 0.64, blue: 0.86, alpha: 1)),
            (NSColor(srgbRed: 0.28, green: 0.90, blue: 0.74, alpha: 1), NSColor(srgbRed: 0.08, green: 0.68, blue: 0.54, alpha: 1))
        ]

        let cellSize = box.width * 0.185
        let gap = box.width * 0.078
        let gridSize = cellSize * 3 + gap * 2
        let origin = CGPoint(x: box.midX - gridSize / 2, y: box.midY - gridSize / 2)

        for row in 0..<3 {
            for col in 0..<3 {
                let idx = row * 3 + col
                let cell = NSRect(x: origin.x + CGFloat(col) * (cellSize + gap),
                                  y: origin.y + CGFloat(2 - row) * (cellSize + gap),
                                  width: cellSize, height: cellSize)
                let cellPath = NSBezierPath(roundedRect: cell, xRadius: cellSize * 0.30, yRadius: cellSize * 0.30)

                NSGraphicsContext.saveGraphicsState()
                let shadow = NSShadow()
                shadow.shadowColor = NSColor.black.withAlphaComponent(0.16)
                shadow.shadowOffset = NSSize(width: 0, height: -size * 0.01)
                shadow.shadowBlurRadius = size * 0.018
                shadow.set()
                NSColor.black.withAlphaComponent(0.01).setFill()
                cellPath.fill()
                NSGraphicsContext.restoreGraphicsState()

                NSGradient(colors: [tilePairs[idx].0, tilePairs[idx].1])?.draw(in: cellPath, angle: -90)
                NSColor.white.withAlphaComponent(0.45).setStroke()
                cellPath.lineWidth = max(1, size * 0.004)
                cellPath.stroke()
            }
        }
        image.unlockFocus()
        return image
    }

    static func pngData(size: Int) -> Data? {
        guard let cgImage = image(size: CGFloat(size)).cgImage(forProposedRect: nil, context: nil, hints: nil),
              let destinationData = CFDataCreateMutable(nil, 0),
              let destination = CGImageDestinationCreateWithData(destinationData, "public.png" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage, nil)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return destinationData as Data
    }
}
