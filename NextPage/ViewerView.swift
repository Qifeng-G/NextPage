import SwiftUI
import PDFKit
import NextPageCore

struct ViewerView: View {
    @EnvironmentObject private var model: AppModel

    @State private var toolbarVisible = true
    @State private var showJump = false
    @State private var jumpText = ""
    @State private var hideTask: Task<Void, Never>?
    @Environment(\.scenePhase) private var scenePhase

    private var viewer: ViewerModel { model.viewer }

    var body: some View {
        ZStack {
            DesignTokens.Palette.bgSecondary.ignoresSafeArea()
            if let document = viewer.currentDocument {
                PDFPageView(
                    document: PDFDocument(url: model.library.fileURL(for: document)) ?? PDFDocument(),
                    pageIndex: Binding(get: { viewer.pageIndex }, set: { viewer.jump(toPage: $0) }),
                    onPageChanged: { viewer.jump(toPage: $0) }
                )
                .ignoresSafeArea()
            }
            VStack {
                if toolbarVisible {
                    toolbar
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                Spacer()
                bottomBar
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { toggleToolbar() }
        .task { scheduleHide() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active, viewer.gestureEnabled {
                model.faceSource.start()
            } else if phase != .active {
                model.faceSource.stop()
            }
        }
        .alert("跳转到页", isPresented: $showJump) {
            TextField("页码", text: $jumpText)
                .keyboardType(.numberPad)
            Button("跳转") {
                if let page = Int(jumpText) { viewer.jump(toPage: page - 1) }
                jumpText = ""
            }
            Button("取消", role: .cancel) { jumpText = "" }
        } message: {
            Text("共 \(viewer.pageCount) 页")
        }
        .overlay(alignment: .bottom) {
            if let toast = viewer.toast {
                Text(toast)
                    .font(DesignTokens.Typography.caption)
                    .padding(.horizontal, DesignTokens.Space.l)
                    .padding(.vertical, DesignTokens.Space.s)
                    .background(Capsule().fill(DesignTokens.Palette.textPrimary.opacity(0.85)))
                    .foregroundStyle(.white)
                    .padding(.bottom, DesignTokens.Space.xxl)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewer.toast)
    }

    private var toolbar: some View {
        HStack(spacing: DesignTokens.Space.m) {
            Button {
                model.closeViewer()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
            }
            .frame(width: DesignTokens.minTapTarget, height: DesignTokens.minTapTarget)

            Spacer()

            Button {
                jumpText = "\(viewer.pageIndex + 1)"
                showJump = true
            } label: {
                Text("\(viewer.pageIndex + 1) / \(viewer.pageCount)")
                    .font(DesignTokens.Typography.mono)
                    .foregroundStyle(DesignTokens.Palette.textPrimary)
            }
            .frame(minHeight: DesignTokens.minTapTarget)

            Spacer()

            Button {
                viewer.previousPage()
            } label: {
                Image(systemName: "chevron.up")
            }
            .frame(width: DesignTokens.minTapTarget, height: DesignTokens.minTapTarget)
            .disabled(viewer.pageIndex <= 0)

            Button {
                viewer.nextPage()
            } label: {
                Image(systemName: "chevron.down")
            }
            .frame(width: DesignTokens.minTapTarget, height: DesignTokens.minTapTarget)
            .disabled(viewer.pageIndex >= viewer.pageCount - 1)

            Button {
                viewer.setGestureEnabled(!viewer.gestureEnabled)
            } label: {
                Image(systemName: viewer.gestureEnabled ? "faceid" : "faceid")
                    .foregroundStyle(viewer.gestureEnabled ? DesignTokens.Palette.accent : DesignTokens.Palette.textPrimary)
            }
            .frame(width: DesignTokens.minTapTarget, height: DesignTokens.minTapTarget)

            Button {
                model.showSettings = true
            } label: {
                Image(systemName: "gearshape")
            }
            .frame(width: DesignTokens.minTapTarget, height: DesignTokens.minTapTarget)
        }
        .padding(.horizontal, DesignTokens.Space.m)
        .padding(.vertical, DesignTokens.Space.xs)
        .background(DesignTokens.Palette.bgPrimary.opacity(0.92))
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    private var bottomBar: some View {
        HStack(alignment: .bottom) {
            if viewer.gestureEnabled {
                StatusChip(status: viewer.trackingStatus)
            }
            Spacer()
            #if DEBUG
            DebugHUDView()
                .frame(width: 160)
            #endif
        }
        .padding(DesignTokens.Space.l)
    }

    private func toggleToolbar() {
        withAnimation(.easeInOut(duration: 0.2)) {
            toolbarVisible.toggle()
        }
        scheduleHide()
    }

    private func scheduleHide() {
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                toolbarVisible = false
            }
        }
    }
}
