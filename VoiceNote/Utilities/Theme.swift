import SwiftUI

enum Theme {
    static let background = Color(hex: "14161C")
    static let surface = Color(hex: "1D2029")
    static let surfaceElevated = Color(hex: "23273350")
    static let divider = Color(hex: "2A2E3A")

    static let textPrimary = Color(hex: "F5F1EA")
    static let textSecondary = Color(hex: "9497A6")

    static let accent = Color(hex: "FF7A45")
    static let vuGreen = Color(hex: "6EE7A8")
    static let vuAmber = Color(hex: "FFB454")
    static let vuRed = Color(hex: "FF5D5D")

    /// Maps a normalized amplitude (0...1) to a VU-meter color band.
    static func vuColor(for amplitude: Float) -> Color {
        switch amplitude {
        case ..<0.5: return vuGreen
        case 0.5..<0.8: return vuAmber
        default: return vuRed
        }
    }
}

extension Color {
    init(hex: String) {
        var hexValue = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexValue = hexValue.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: hexValue).scanHexInt64(&rgb)

        let r = Double((rgb & 0xFF0000) >> 16) / 255
        let g = Double((rgb & 0x00FF00) >> 8) / 255
        let b = Double(rgb & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
