import SwiftUI
import NextPageCore

struct StatusChip: View {
    let status: TrackingStatus

    var body: some View {
        HStack(spacing: DesignTokens.Space.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(DesignTokens.Typography.caption)
                .foregroundStyle(DesignTokens.Palette.textPrimary)
        }
        .padding(.horizontal, DesignTokens.Space.m)
        .padding(.vertical, DesignTokens.Space.s)
        .background(Capsule().fill(DesignTokens.Palette.bgPrimary.opacity(0.9)))
        .overlay(Capsule().strokeBorder(DesignTokens.Palette.border, lineWidth: 1))    }

    private var label: String {
        switch status {
        case .off: return "手势关"
        case .searching: return "寻找面部…"
        case .tracking: return "识别中"
        case .noFace: return "未检测到面部"
        case .noPermission: return "没有相机权限"
        case .unsupported: return "设备不支持"
        }
    }

    private var color: Color {
        switch status {
        case .off: return DesignTokens.Palette.textSecondary
        case .searching: return DesignTokens.Palette.warningText
        case .tracking: return DesignTokens.Palette.successText
        case .noFace: return DesignTokens.Palette.warningText
        case .noPermission: return DesignTokens.Palette.errorText
        case .unsupported: return DesignTokens.Palette.errorText
        }
    }
}
