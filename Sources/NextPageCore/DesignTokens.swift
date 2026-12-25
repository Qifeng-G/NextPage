import SwiftUI

public extension Color {
    init(hex: UInt32) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }
}

/// Single source of truth for the Notion-style minimal design system.
public enum DesignTokens {
    public enum Palette {
        public static let bgPrimary = Color(hex: 0xFFFFFF)
        public static let bgSecondary = Color(hex: 0xF7F7F5)
        public static let bgTertiary = Color(hex: 0xF1F1EF)
        public static let border = Color(hex: 0xE9E9E7)
        public static let textPrimary = Color(hex: 0x37352F)
        public static let textSecondary = Color(hex: 0x787774)
        public static let textTertiary = Color(hex: 0x9B9A97)
        public static let accent = Color(hex: 0x2383E2)

        public static let successText = Color(hex: 0x448361)
        public static let successBg = Color(hex: 0xEDF3EC)
        public static let warningText = Color(hex: 0xCB912F)
        public static let warningBg = Color(hex: 0xFBF3DB)
        public static let errorText = Color(hex: 0xD44C47)
        public static let errorBg = Color(hex: 0xFDEBEC)
        public static let neutralText = Color(hex: 0x787774)
        public static let neutralBg = Color(hex: 0xF1F1EF)
    }

    public enum Typography {
        public static let pageTitle = Font.system(size: 28, weight: .semibold)
        public static let sectionTitle = Font.system(size: 22, weight: .semibold)
        public static let subtitle = Font.system(size: 17, weight: .semibold)
        public static let body = Font.system(size: 16)
        public static let caption = Font.system(size: 13)
        public static let button = Font.system(size: 15, weight: .medium)
        public static let mono = Font.system(size: 14).monospacedDigit()
    }

    public enum Space {
        public static let xs: CGFloat = 4
        public static let s: CGFloat = 8
        public static let m: CGFloat = 12
        public static let l: CGFloat = 16
        public static let xl: CGFloat = 24
        public static let xxl: CGFloat = 32
        public static let pageMargin: CGFloat = 16
    }

    public enum Radius {
        public static let small: CGFloat = 4
        public static let medium: CGFloat = 8
        public static let large: CGFloat = 12
    }

    public static let minTapTarget: CGFloat = 44
    public static let toolbarHeight: CGFloat = 44
}
