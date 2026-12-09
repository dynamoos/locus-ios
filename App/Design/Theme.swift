import SwiftUI

/// Brand colors, type and surfaces shared by every screen.
enum Theme {
    static let violet = Color(red: 0x61 / 255, green: 0x2B / 255, blue: 0xD2 / 255)
    static let violetSoft = Color(red: 0x61 / 255, green: 0x2B / 255, blue: 0xD2 / 255).opacity(0.1)
    static let live = Color(red: 0x16 / 255, green: 0xA3 / 255, blue: 0x4A / 255)
    static let warning = Color(red: 0xE1 / 255, green: 0x6A / 255, blue: 0x2C / 255)

    /// Rounded brand face for titles and numbers that should stand out.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom("Comfortaa-Bold", size: size, relativeTo: style)
    }
}

extension View {
    /// Floating surface over the map: plain background with one soft shadow.
    func floatingSurface<S: Shape>(_ shape: S) -> some View {
        background(Color(.systemBackground), in: shape)
            .shadow(color: .black.opacity(0.14), radius: 18, y: 6)
    }
}
