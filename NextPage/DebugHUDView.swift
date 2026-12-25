import SwiftUI
import NextPageCore

struct DebugHUDView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        let viewer = model.viewer
        VStack(alignment: .leading, spacing: DesignTokens.Space.xs) {
            Text("Debug")
                .font(DesignTokens.Typography.caption)
                .foregroundStyle(DesignTokens.Palette.textSecondary)
            meter("努嘴", value: viewer.lastPucker, threshold: viewer.puckerThreshold, range: 0...1)
            meter("转头", value: abs(viewer.lastYaw), threshold: viewer.yawThreshold, range: 0...60)
            Text(String(format: "yaw %+.1f°", viewer.lastYaw))
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(DesignTokens.Palette.textSecondary)
            Text("页 \(viewer.pageIndex + 1)/\(viewer.pageCount)")
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(DesignTokens.Palette.textSecondary)
        }
        .padding(DesignTokens.Space.m)
        .background(RoundedRectangle(cornerRadius: DesignTokens.Radius.medium).fill(DesignTokens.Palette.bgPrimary.opacity(0.92)))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.Radius.medium).strokeBorder(DesignTokens.Palette.border, lineWidth: 1))
    }

    private func meter(_ title: String, value: Double, threshold: Double, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.2f", value))
            }
            .font(.system(.caption2, design: .monospaced))
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(DesignTokens.Palette.bgTertiary)
                    Capsule().fill(DesignTokens.Palette.accent)
                        .frame(width: proxy.size.width * CGFloat(min(max(value / range.upperBound, 0), 1)))
                    Rectangle()
                        .fill(DesignTokens.Palette.errorText)
                        .frame(width: 2)
                        .offset(x: proxy.size.width * CGFloat(min(max(threshold / range.upperBound, 0), 1)) - 1)
                }
            }
            .frame(height: 6)
        }
    }
}
