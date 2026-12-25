import SwiftUI
import NextPageCore

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss

    private var viewer: ViewerModel { model.viewer }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("努嘴灵敏度")
                        Spacer()
                        Text(String(format: "%.2f", viewer.puckerThreshold))
                            .font(DesignTokens.Typography.mono)
                            .foregroundStyle(DesignTokens.Palette.textSecondary)
                    }
                    Slider(
                        value: Binding(get: { viewer.puckerThreshold }, set: { viewer.setPuckerThreshold($0) }),
                        in: 0.30...0.90,
                        step: 0.01
                    )
                    Text("越小越容易触发（也更易误触）。一边看 Debug 面板一边调，直到正常吹奏不会误翻。")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Palette.textSecondary)
                    HStack(spacing: DesignTokens.Space.s) {
                        presetButton("保守", preset: .low)
                        presetButton("默认", preset: .medium)
                        presetButton("灵敏", preset: .high)
                    }
                    .buttonStyle(.bordered)
                } header: {
                    Text("努嘴 → 下一页")
                }

                Section {
                    Toggle("转头翻页", isOn: Binding(
                        get: { viewer.headTurnEnabled },
                        set: { viewer.setHeadTurnEnabled($0) }
                    ))
                    HStack {
                        Text("转头角度")
                        Spacer()
                        Text(String(format: "%.0f°", viewer.yawThreshold))
                            .font(DesignTokens.Typography.mono)
                            .foregroundStyle(DesignTokens.Palette.textSecondary)
                    }
                    Slider(
                        value: Binding(get: { viewer.yawThreshold }, set: { viewer.setYawThreshold($0) }),
                        in: 15...45,
                        step: 1
                    )
                    .disabled(!viewer.headTurnEnabled)
                    Text("左转 → 上一页，右转 → 下一页。角度越小越灵敏。")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Palette.textSecondary)
                } header: {
                    Text("转头")
                }

                Section {
                    Text("相机画面只在本机实时转换为表情系数和头部角度，不保存任何图像，也不会上传。")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Palette.textSecondary)
                } header: {
                    Text("隐私")
                }

                Section {
                    Button("恢复默认设置", role: .destructive) {
                        model.restoreDefaults()
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private func presetButton(_ title: String, preset: SensitivityPreset) -> some View {
        Button(title) {
            viewer.applyPreset(preset)
        }
    }
}
