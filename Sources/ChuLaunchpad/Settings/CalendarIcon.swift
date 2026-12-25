import AppKit

@MainActor
enum CalendarIcon {
    static let path = "/System/Applications/Calendar.app"
    private static var cached: (day: Date, language: AppLanguage, image: NSImage)?

    static func image() -> NSImage {
        let now = Date()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let day = calendar.startOfDay(for: now)
        let language = L10n.currentLanguage
        if let cached, cached.day == day, cached.language == language { return cached.image }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: language.rawValue)
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "EEE"
        let weekday = formatter.string(from: now)
        let number = String(calendar.component(.day, from: now))
        let image = NSImage(size: NSSize(width: 128, height: 128))
        image.lockFocus()
        let shadow = NSShadow()
        shadow.shadowOffset = NSSize(width: 0, height: -2)
        shadow.shadowBlurRadius = 4
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.24)
        shadow.set()
        let tile = NSBezierPath(roundedRect: NSRect(x: 13, y: 13, width: 102, height: 102),
                                xRadius: 25, yRadius: 25)
        NSColor.white.setFill()
        tile.fill()
        NSShadow().set()
        NSGradient(starting: .white, ending: NSColor(white: 0.96, alpha: 1))?.draw(in: tile, angle: -90)
        func label(_ value: String, _ font: NSFont, _ color: NSColor, y: CGFloat) {
            let text = NSAttributedString(string: value, attributes: [.font: font, .foregroundColor: color])
            let size = text.size()
            text.draw(at: NSPoint(x: 64 - size.width / 2, y: y - size.height / 2))
        }
        label(weekday, .systemFont(ofSize: 18, weight: .semibold), .systemRed, y: 93)
        label(number, .systemFont(ofSize: 62, weight: .regular), .black, y: 52)
        image.unlockFocus()
        cached = (day, language, image)
        return image
    }
}
