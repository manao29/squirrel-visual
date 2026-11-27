import SwiftUI
import AppKit

enum NavTab: String, CaseIterable, Identifiable {
    case appearance = "外观与主题"
    case liur = "虾米与显示"
    case candidate = "候选栏与方案"
    case deploy = "部署与备份"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .appearance: return "paintpalette"
        case .liur: return "character.book.closed"
        case .candidate: return "list.number"
        case .deploy: return "arrow.triangle.2.circlepath"
        }
    }
}

private enum SnippyPalette {
    static let royalTop = Color(red: 0.19, green: 0.46, blue: 0.98)
    static let royalBottom = Color(red: 0.11, green: 0.35, blue: 0.88)
    static let royalAccent = Color(red: 0.14, green: 0.40, blue: 0.94)
    static let royalSoftFill = Color(red: 0.14, green: 0.40, blue: 0.94).opacity(0.11)
    static let canvasBg = Color(NSColor.windowBackgroundColor)
    static let cardBg = Color(NSColor.textBackgroundColor)
    static let hairline = Color.primary.opacity(0.075)
}

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .followsWindowActiveState
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

struct SettingsCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(SnippyPalette.royalAccent)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)
            }
            content
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(SnippyPalette.cardBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(SnippyPalette.hairline, lineWidth: 0.8)
        )
    }
}

struct SettingsView: View {
    @ObservedObject var store: ConfigStore

    var body: some View {
        HStack(spacing: 0) {
            // MARK: Snippy-inspired Minimalist Frosted Sidebar
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 9) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [SnippyPalette.royalTop, SnippyPalette.royalBottom],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 28, height: 28)
                            .shadow(color: SnippyPalette.royalAccent.opacity(0.28), radius: 5, y: 2)
                        Image(systemName: "keyboard")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 0.5) {
                        Text("鼠须管设置")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("RimeControl")
                            .font(.system(size: 10.5))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 34)
                .padding(.bottom, 14)

                VStack(spacing: 3) {
                    ForEach(NavTab.allCases) { tab in
                        let selected = (store.selectedTab == tab)
                        Button {
                            store.selectedTab = tab
                        } label: {
                            HStack(spacing: 9) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 13, weight: selected ? .semibold : .regular))
                                    .foregroundColor(selected ? .white : .secondary)
                                    .frame(width: 18)
                                Text(tab.rawValue)
                                    .font(.system(size: 13, weight: selected ? .medium : .regular))
                                    .foregroundColor(selected ? .white : .primary)
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(selected
                                          ? AnyShapeStyle(LinearGradient(
                                              colors: [SnippyPalette.royalTop, SnippyPalette.royalBottom],
                                              startPoint: .top,
                                              endPoint: .bottom
                                            ))
                                          : AnyShapeStyle(Color.clear))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    Divider().opacity(0.45).padding(.bottom, 4)
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.green.opacity(0.85))
                            .frame(width: 6, height: 6)
                        Text(store.activeSchema)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    Text(store.activeLightTheme?.name ?? store.style.lightScheme)
                        .font(.system(size: 10.5))
                        .foregroundColor(.secondary.opacity(0.85))
                        .lineLimit(1)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
            .frame(width: 184)
            .background(VisualEffectView(material: .sidebar, blendingMode: .behindWindow))

            Divider().opacity(0.6)

            // MARK: Right Preferences Canvas
            VStack(spacing: 0) {
                CandidatePreviewCard(store: store)
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 10)

                Divider().opacity(0.45)

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        switch store.selectedTab {
                        case .appearance:
                            AppearanceSection(store: store, themeSearch: $store.themeSearch)
                        case .liur:
                            LiurSection(store: store)
                        case .candidate:
                            CandidateSection(store: store)
                        case .deploy:
                            DeployBackupSection(store: store)
                        }
                    }
                    .padding(18)
                }

                Divider().opacity(0.45)

                // Quiet Unified Bottom Bar
                HStack(spacing: 10) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(store.isError ? Color.red : (store.hasUnsavedChanges ? Color.orange : Color.green))
                            .frame(width: 7, height: 7)
                        Text(store.statusMessage)
                            .font(.system(size: 11.5))
                            .foregroundColor(store.isError ? .red : .secondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    Button("重新加载") {
                        store.reloadFromDisk()
                    }
                    .controlSize(.regular)
                    .disabled(store.isBusy)

                    Button("仅保存") {
                        store.saveOnly()
                    }
                    .controlSize(.regular)
                    .disabled(store.isBusy)

                    Button {
                        store.saveAndDeploy()
                    } label: {
                        HStack(spacing: 5) {
                            if store.isBusy {
                                ProgressView()
                                    .controlSize(.small)
                            } else {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 11))
                            }
                            Text("保存并重新部署")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(SnippyPalette.royalAccent)
                    .controlSize(.regular)
                    .disabled(store.isBusy)
                    .keyboardShortcut("s", modifiers: .command)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(SnippyPalette.canvasBg)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SnippyPalette.canvasBg)
        }
        .frame(minWidth: 860, minHeight: 620)
    }
}

// MARK: - Realistic Live Candidate Preview

struct CandidatePreviewCard: View {
    @ObservedObject var store: ConfigStore

    private var theme: ThemeInfo? { store.activeLightTheme }

    private var sampleCandidates: [(String, String)] {
        let base: [(String, String)] = [
            ("简约", "簡約"),
            ("键盘", "鍵盤"),
            ("界面", "介面"),
            ("视觉", "視覺"),
            ("舒适", "舒適"),
            ("顺滑", "順滑"),
            ("主题", "主題"),
            ("配置", "配置"),
            ("部署", "部署")
        ]
        let count = max(1, min(9, store.defaults.pageSize))
        return Array(base.prefix(count))
    }

    private var showsComment: Bool {
        let fmt = store.style.candidateFormat
        if fmt.contains("[label]") || fmt.contains("[candidate]") {
            return fmt.contains("[comment]") && store.liur.simplifierTips != "none"
        }
        return store.liur.simplifierTips != "none"
    }

    var body: some View {
        let bg = Color.fromSquirrelHex(theme?.backColor, fallback: .white)
        let border = Color.fromSquirrelHex(theme?.borderColor, fallback: .gray.opacity(0.25))
        let hiBg = Color.fromSquirrelHex(theme?.hilitedCandidateBackColor, fallback: .blue)
        let hiText = Color.fromSquirrelHex(theme?.hilitedCandidateTextColor, fallback: .white)
        let hiLabel = Color.fromSquirrelHex(theme?.hilitedCandidateLabelColor, fallback: .white.opacity(0.85))
        let hiComment = Color.fromSquirrelHex(theme?.hilitedCommentTextColor, fallback: .white.opacity(0.75))
        let text = Color.fromSquirrelHex(theme?.candidateTextColor, fallback: .primary)
        let label = Color.fromSquirrelHex(theme?.labelColor, fallback: .secondary)
        let comment = Color.fromSquirrelHex(theme?.commentTextColor, fallback: .secondary)
        let preText = Color.fromSquirrelHex(theme?.hilitedTextColor, fallback: .blue)

        let cr = CGFloat(max(0, store.style.cornerRadius))
        let hcr = CGFloat(max(0, store.style.hilitedCornerRadius))
        let sh = CGFloat(max(0, store.style.shadowSize))
        // Exact SquirrelTheme.swift formulas:
        let edgeInsetW = CGFloat(max(0, store.style.borderWidth + store.style.cornerRadius))
        let edgeInsetH = CGFloat(max(0, store.style.borderHeight + store.style.cornerRadius))
        let borderLineW = CGFloat(max(0, min(store.style.borderHeight, store.style.borderWidth)))

        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: store.style.inlinePreedit ? 0 : 6) {
                if !store.style.inlinePreedit {
                    Text("JNY")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(preText)
                        .padding(.horizontal, 4)
                }

                if store.style.candidateListLayout == "stacked" {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(sampleCandidates.prefix(3).enumerated()), id: \.offset) { idx, item in
                            candidateRow(
                                index: idx, item: item,
                                hiBg: hiBg, hiText: hiText, hiLabel: hiLabel, hiComment: hiComment,
                                text: text, label: label, comment: comment, hcr: hcr, sh: sh
                            )
                        }
                    }
                } else {
                    HStack(spacing: 4) {
                        ForEach(Array(sampleCandidates.enumerated()), id: \.offset) { idx, item in
                            candidateRow(
                                index: idx, item: item,
                                hiBg: hiBg, hiText: hiText, hiLabel: hiLabel, hiComment: hiComment,
                                text: text, label: label, comment: comment, hcr: hcr, sh: sh
                            )
                        }
                        if store.style.showPaging {
                            Text("‹ ›")
                                .font(.system(size: 12))
                                .foregroundColor(label)
                                .padding(.leading, 4)
                        }
                    }
                }
            }
            .padding(.vertical, max(2, edgeInsetH))
            .padding(.horizontal, max(3, edgeInsetW))
            .background(
                RoundedRectangle(cornerRadius: cr, style: .continuous)
                    .fill(store.style.translucency ? bg.opacity(0.84) : bg)
                    .shadow(color: .black.opacity(0.11), radius: 8, x: 0, y: 2.5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cr, style: .continuous)
                    .stroke(borderLineW > 0 ? border : Color.primary.opacity(0.085), lineWidth: borderLineW > 0 ? borderLineW : 0.75)
            )

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 2.5) {
                Text(theme?.name ?? store.style.lightScheme)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                Text("字号 \(store.style.fontPoint)pt · 圆角 \(store.style.cornerRadius)/\(store.style.hilitedCornerRadius) · 阴影 \(store.style.shadowSize)")
                    .font(.system(size: 10.5))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                Text("实际留白 \(Int(edgeInsetW))×\(Int(edgeInsetH))pt")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary.opacity(0.8))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(SnippyPalette.cardBg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(SnippyPalette.hairline, lineWidth: 0.8)
        )
    }

    @ViewBuilder
    private func candidateRow(
        index: Int,
        item: (String, String),
        hiBg: Color,
        hiText: Color,
        hiLabel: Color,
        hiComment: Color,
        text: Color,
        label: Color,
        comment: Color,
        hcr: CGFloat,
        sh: CGFloat
    ) -> some View {
        let isSelected = (index == 0)
        let word = store.liur.simplificationDefault ? item.0 : item.1
        let fontPt = CGFloat(max(12, min(26, store.style.fontPoint)))
        let labelPt = CGFloat(max(9, min(18, store.style.labelFontPoint)))

        HStack(alignment: .firstTextBaseline, spacing: 3.5) {
            Text("\(index + 1)")
                .font(.system(size: labelPt, weight: .regular))
                .foregroundColor(isSelected ? hiLabel : label)
            Text(word)
                .font(previewFont(size: fontPt))
                .foregroundColor(isSelected ? hiText : text)
            if showsComment && item.0 != item.1 {
                Text(item.1)
                    .font(.system(size: max(10, labelPt)))
                    .foregroundColor(isSelected ? hiComment : comment)
            }
        }
        // Balanced vertical-to-horizontal ratio matching Squirrel's highlighted pill
        .padding(.horizontal, 6.5)
        .padding(.vertical, 4.5)
        .background(
            Group {
                if isSelected {
                    RoundedRectangle(cornerRadius: hcr, style: .continuous)
                        .fill(hiBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: hcr, style: .continuous)
                                .stroke(sh > 0 ? Color.black.opacity(0.15) : .clear, lineWidth: 0.5)
                        )
                        .shadow(color: sh > 0 ? Color.black.opacity(0.20) : .clear, radius: sh, x: sh / 2, y: sh / 2)
                }
            }
        )
    }

    private func previewFont(size: CGFloat) -> Font {
        let face = store.style.fontFace.lowercased()
        if face.contains("songti") {
            return .custom("Songti SC", size: size)
        } else if face.contains("kaiti") {
            return .custom("Kaiti SC", size: size)
        } else if face.contains("semibold") {
            return .system(size: size, weight: .semibold)
        } else if face.contains("regular") {
            return .system(size: size, weight: .regular)
        }
        return .system(size: size, weight: .medium)
    }
}

// MARK: - Tab 1: Appearance & Themes

struct AppearanceSection: View {
    @ObservedObject var store: ConfigStore
    @Binding var themeSearch: String

    private var filteredThemes: [ThemeInfo] {
        let q = themeSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return store.themes }
        return store.themes.filter { $0.id.lowercased().contains(q) || $0.name.lowercased().contains(q) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsCard(title: "主题切换", icon: "sparkles.rectangle.stack") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("浅色模式主题").font(.caption).foregroundColor(.secondary)
                            Picker("", selection: Binding(
                                get: { store.style.lightScheme },
                                set: { newId in
                                    store.style.lightScheme = newId
                                    store.syncStyleFromTheme(newId)
                                }
                            )) {
                                ForEach(store.themes) { t in
                                    Text("\(t.name) (\(t.id))").tag(t.id)
                                }
                            }
                            .labelsHidden()
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("深色模式主题").font(.caption).foregroundColor(.secondary)
                            Picker("", selection: Binding(
                                get: { store.style.darkScheme },
                                set: { store.style.darkScheme = $0; store.markDirty() }
                            )) {
                                ForEach(store.themes) { t in
                                    Text("\(t.name) (\(t.id))").tag(t.id)
                                }
                            }
                            .labelsHidden()
                        }

                        Button("深色同步浅色") {
                            store.style.darkScheme = store.style.lightScheme
                            store.markDirty()
                        }
                        .padding(.top, 16)
                    }

                    TextField("搜索主题名称或 ID...", text: $themeSearch)
                        .textFieldStyle(.roundedBorder)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 168), spacing: 10)], spacing: 10) {
                        ForEach(filteredThemes) { t in
                            ThemeSwatchCard(
                                theme: t,
                                isLightSelected: store.style.lightScheme == t.id,
                                isDarkSelected: store.style.darkScheme == t.id
                            ) {
                                store.style.lightScheme = t.id
                                store.syncStyleFromTheme(t.id)
                            }
                        }
                    }
                }
            }

            SettingsCard(title: "候选条排版与阴影微调", icon: "slider.horizontal.3") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Toggle("同步覆盖到当前浅色主题 (\(store.style.lightScheme))", isOn: $store.applyStyleToActiveTheme)
                            .font(.callout.weight(.medium))
                        Spacer()
                        Button {
                            store.resetActiveThemeToDefault()
                        } label: {
                            Label("恢复此主题默认", systemImage: "arrow.counterclockwise")
                                .font(.caption)
                        }
                        .controlSize(.small)
                        .disabled(store.isBusy)
                        .help("将当前主题的尺寸、圆角、边距、阴影等恢复到出厂最佳预设")
                    }

                    HStack(spacing: 16) {
                        Picker("", selection: Binding(
                            get: { store.style.candidateListLayout },
                            set: { store.style.candidateListLayout = $0; store.markDirty() }
                        )) {
                            Text("横排 (linear)").tag("linear")
                            Text("竖排 (stacked)").tag("stacked")
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 200)

                        Toggle("行内嵌入编码", isOn: Binding(
                            get: { store.style.inlinePreedit },
                            set: { store.style.inlinePreedit = $0; store.markDirty() }
                        ))

                        Toggle("翻页箭头", isOn: Binding(
                            get: { store.style.showPaging },
                            set: { store.style.showPaging = $0; store.markDirty() }
                        ))
                    }

                    HStack(spacing: 16) {
                        Toggle("窗口毛玻璃半透明 (translucency)", isOn: Binding(
                            get: { store.style.translucency },
                            set: { store.style.translucency = $0; store.markDirty() }
                        ))

                        Picker("切换状态提示浮窗", selection: Binding(
                            get: { store.style.showNotificationsWhen },
                            set: { store.style.showNotificationsWhen = $0; store.markDirty() }
                        )) {
                            Text("适时 (appropriate)").tag("appropriate")
                            Text("总是 (always)").tag("always")
                            Text("从不 (never)").tag("never")
                        }
                        .frame(width: 240)
                    }

                    Divider().opacity(0.45)

                    VStack(spacing: 9) {
                        sliderRow("选中项悬浮阴影 (shadow_size)", value: Binding(
                            get: { store.style.shadowSize },
                            set: { store.style.shadowSize = $0; store.markDirty() }
                        ), range: 0...12)

                        Text("说明：Squirrel 原生阴影为柔和黑影+细描边；外框圆角 (corner_radius) 会与边距叠加，直接影响候选条留白大小。")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: 18) {
                            sliderRow("外框圆角 (corner_radius)", value: Binding(
                                get: { store.style.cornerRadius },
                                set: { store.style.cornerRadius = $0; store.markDirty() }
                            ), range: 0...20)

                            sliderRow("选中圆角 (hilited_corner)", value: Binding(
                                get: { store.style.hilitedCornerRadius },
                                set: { store.style.hilitedCornerRadius = $0; store.markDirty() }
                            ), range: 0...20)
                        }

                        HStack(spacing: 18) {
                            sliderRow("上下边距 (border_height)", value: Binding(
                                get: { store.style.borderHeight },
                                set: { store.style.borderHeight = $0; store.markDirty() }
                            ), range: -4...14)

                            sliderRow("左右边距 (border_width)", value: Binding(
                                get: { store.style.borderWidth },
                                set: { store.style.borderWidth = $0; store.markDirty() }
                            ), range: -4...16)
                        }

                        HStack(spacing: 18) {
                            sliderRow("候选字号 (font_point)", value: Binding(
                                get: { store.style.fontPoint },
                                set: { store.style.fontPoint = $0; store.markDirty() }
                            ), range: 12...26)

                            sliderRow("序号字号 (label_font)", value: Binding(
                                get: { store.style.labelFontPoint },
                                set: { store.style.labelFontPoint = $0; store.markDirty() }
                            ), range: 9...18)
                        }
                    }

                    Divider().opacity(0.45)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("候选词显示格式 (candidate_format)").font(.caption).foregroundColor(.secondary)
                        HStack {
                            TextField("", text: Binding(
                                get: { store.style.candidateFormat },
                                set: { store.style.candidateFormat = $0; store.markDirty() }
                            ))
                            .textFieldStyle(.roundedBorder)
                            .font(.system(.body, design: .monospaced))

                            Button("标准含注释") { store.style.candidateFormat = "[label] [candidate] [comment]"; store.markDirty() }
                            Button("极简隐藏注释") { store.style.candidateFormat = "[label] [candidate]"; store.markDirty() }
                            Button("紧凑 %c %@") { store.style.candidateFormat = "%c %@"; store.markDirty() }
                        }
                        Text("提示：选择「极简隐藏注释」会从皮肤层全局隐藏所有注释（含繁体提示与反查码）。")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    private func sliderRow(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .frame(minWidth: 155, alignment: .leading)
            Slider(
                value: Binding(
                    get: { Double(value.wrappedValue) },
                    set: { value.wrappedValue = Int($0.rounded()) }
                ),
                in: Double(range.lowerBound)...Double(range.upperBound),
                step: 1
            )
            .tint(SnippyPalette.royalAccent)
            Text("\(value.wrappedValue)")
                .font(.caption.monospacedDigit())
                .frame(width: 26, alignment: .trailing)
        }
    }
}

struct ThemeSwatchCard: View {
    let theme: ThemeInfo
    let isLightSelected: Bool
    let isDarkSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        let bg = Color.fromSquirrelHex(theme.backColor, fallback: .white)
        let hi = Color.fromSquirrelHex(theme.hilitedCandidateBackColor, fallback: .blue)
        let hiTxt = Color.fromSquirrelHex(theme.hilitedCandidateTextColor, fallback: .white)
        let txt = Color.fromSquirrelHex(theme.candidateTextColor, fallback: .black)

        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Text("1 简")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(hiTxt)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(RoundedRectangle(cornerRadius: 4.5, style: .continuous).fill(hi))
                    Text("2 繁")
                        .font(.system(size: 11))
                        .foregroundColor(txt)
                    Spacer()
                    if let sh = theme.shadowSize, sh > 0 {
                        Image(systemName: "sparkle")
                            .font(.system(size: 10))
                            .foregroundColor(hi)
                    }
                }
                .padding(7)
                .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(bg))
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(Color.primary.opacity(0.09), lineWidth: 0.6))

                HStack(spacing: 4) {
                    Text(theme.name)
                        .font(.system(size: 11.5, weight: .medium))
                        .lineLimit(1)
                    Spacer()
                    if isLightSelected {
                        Text("浅").font(.system(size: 9.5, weight: .bold))
                            .foregroundColor(SnippyPalette.royalAccent)
                            .padding(.horizontal, 5).padding(.vertical, 1)
                            .background(Capsule().fill(SnippyPalette.royalSoftFill))
                    }
                    if isDarkSelected {
                        Text("深").font(.system(size: 9.5, weight: .bold))
                            .foregroundColor(.purple)
                            .padding(.horizontal, 5).padding(.vertical, 1)
                            .background(Capsule().fill(Color.purple.opacity(0.14)))
                    }
                }
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(isLightSelected ? SnippyPalette.royalSoftFill : SnippyPalette.canvasBg.opacity(0.65))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(isLightSelected ? SnippyPalette.royalAccent : SnippyPalette.hairline, lineWidth: isLightSelected ? 1.4 : 0.8)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tab 2: Liur Switches

struct LiurSection: View {
    @ObservedObject var store: ConfigStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsCard(title: "简体模式下的繁体提示 (simplifier/tips)", icon: "textformat.abc") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("", selection: Binding(
                        get: { store.liur.simplifierTips },
                        set: { store.liur.simplifierTips = $0; store.markDirty() }
                    )) {
                        Text("关闭繁体显示 (none)").tag("none")
                        Text("仅单字显示繁体 (char)").tag("char")
                        Text("全部显示繁体 (all)").tag("all")
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)

                    Text("对应 liur.custom.yaml 中的 simplifier/tips。切换为「关闭繁体显示」后，打字时候选词旁不再附加传统汉字注释。")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            SettingsCard(title: "蝦米輸入法默认开关 (liur.custom.yaml)", icon: "switch.2") {
                VStack(alignment: .leading, spacing: 11) {
                    Toggle("默认输出简体中文 (simplification · 快捷键 Control+.)", isOn: Binding(
                        get: { store.liur.simplificationDefault },
                        set: { store.liur.simplificationDefault = $0; store.markDirty() }
                    ))

                    Toggle("开启逐码补全提示 (translator/enable_completion)", isOn: Binding(
                        get: { store.liur.enableCompletion },
                        set: { store.liur.enableCompletion = $0; store.markDirty() }
                    ))

                    Toggle("默认开启无虾米字码反查 (liu_w2c · 快捷键 Control+')", isOn: Binding(
                        get: { store.liur.liuW2cDefault },
                        set: { store.liur.liuW2cDefault = $0; store.markDirty() }
                    ))

                    Toggle("默认启用扩充字集 (extended_charset · 快捷键 Control+/)", isOn: Binding(
                        get: { store.liur.extendedCharsetDefault },
                        set: { store.liur.extendedCharsetDefault = $0; store.markDirty() }
                    ))

                    Toggle("拼音/注音反查启用台湾用语转换 (zh_tw)", isOn: Binding(
                        get: { store.liur.zhTwDefault },
                        set: { store.liur.zhTwDefault = $0; store.markDirty() }
                    ))
                }
            }
        }
    }
}

// MARK: - Tab 3: Candidate & Schemas

struct CandidateSection: View {
    @ObservedObject var store: ConfigStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsCard(title: "候选栏全局参数 (default.custom.yaml)", icon: "list.number") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("每页候选词个数 (menu/page_size)")
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach([3, 4, 5, 6, 7, 8, 9], id: \.self) { n in
                                Button("\(n)") {
                                    store.defaults.pageSize = n
                                    store.markDirty()
                                }
                                .buttonStyle(.bordered)
                                .tint(store.defaults.pageSize == n ? SnippyPalette.royalAccent : .secondary)
                            }
                        }
                    }

                    HStack {
                        Text("重码选择键 (alternative_select_keys)")
                        Spacer()
                        TextField("0123456789", text: Binding(
                            get: { store.defaults.alternativeSelectKeys },
                            set: { store.defaults.alternativeSelectKeys = $0; store.markDirty() }
                        ))
                        .textFieldStyle(.roundedBorder)
                        .font(.system(.body, design: .monospaced))
                        .frame(width: 180)
                    }

                    Divider().opacity(0.45)

                    HStack(spacing: 16) {
                        asciiKeyPicker("左 Shift", value: Binding(
                            get: { store.defaults.shiftLBehavior },
                            set: { store.defaults.shiftLBehavior = $0; store.markDirty() }
                        ))
                        asciiKeyPicker("右 Shift", value: Binding(
                            get: { store.defaults.shiftRBehavior },
                            set: { store.defaults.shiftRBehavior = $0; store.markDirty() }
                        ))
                        asciiKeyPicker("Caps Lock", value: Binding(
                            get: { store.defaults.capsLockBehavior },
                            set: { store.defaults.capsLockBehavior = $0; store.markDirty() }
                        ))
                    }
                }
            }

            SettingsCard(title: "已启用输入方案 (schema_list)", icon: "checklist") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 195), spacing: 10)], alignment: .leading, spacing: 8) {
                    ForEach(store.defaults.availableSchemas) { sc in
                        Toggle(isOn: Binding(
                            get: { store.defaults.enabledSchemas.contains(sc.id) },
                            set: { enabled in
                                if enabled {
                                    if !store.defaults.enabledSchemas.contains(sc.id) {
                                        store.defaults.enabledSchemas.append(sc.id)
                                    }
                                } else if store.defaults.enabledSchemas.count > 1 {
                                    store.defaults.enabledSchemas.removeAll { $0 == sc.id }
                                }
                                store.markDirty()
                            }
                        )) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(sc.name).font(.callout)
                                Text(sc.id).font(.caption2).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }

            SettingsCard(title: "内置实时快捷键速查", icon: "command") {
                VStack(alignment: .leading, spacing: 6) {
                    shortcutRow("Control + `", "打开方案选单（实时切换方案与开关）")
                    shortcutRow("Control + .", "实时切换 简体 / 繁體")
                    shortcutRow("Control + '", "实时切换 无虾米字码反查")
                    shortcutRow("Control + /", "实时切换 常用 / 扩充字集")
                    shortcutRow("Shift + Space", "实时切换 半角 / 全角")
                }
            }
        }
    }

    private func asciiKeyPicker(_ title: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundColor(.secondary)
            Picker("", selection: value) {
                Text("不处理 (noop)").tag("noop")
                Text("清码切英文 (clear)").tag("clear")
                Text("上屏编码 (commit_code)").tag("commit_code")
                Text("上屏候选 (commit_text)").tag("commit_text")
                Text("临时英文 (inline_ascii)").tag("inline_ascii")
            }
            .labelsHidden()
        }
    }

    private func shortcutRow(_ key: String, _ desc: String) -> some View {
        HStack {
            Text(key)
                .font(.caption.monospaced().weight(.semibold))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 4).fill(Color.secondary.opacity(0.14)))
            Text(desc).font(.caption)
            Spacer()
        }
    }
}

// MARK: - Tab 4: Deploy & Backup

struct DeployBackupSection: View {
    @ObservedObject var store: ConfigStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsCard(title: "鼠须管运维操作", icon: "wrench.and.screwdriver") {
                HStack(spacing: 10) {
                    Button {
                        store.deploySquirrel()
                    } label: {
                        Label("立即重新部署", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(SnippyPalette.royalAccent)
                    .disabled(store.isBusy)

                    Button {
                        store.syncUserData()
                    } label: {
                        Label("同步用户资料", systemImage: "icloud.and.arrow.up")
                    }
                    .disabled(store.isBusy)

                    Button {
                        store.openRimeDirectory()
                    } label: {
                        Label("打开 Rime 目录", systemImage: "folder")
                    }

                    Button {
                        store.resetAllThemesToDefault()
                    } label: {
                        Label("恢复全部主题默认", systemImage: "arrow.counterclockwise")
                    }
                    .disabled(store.isBusy)
                }
            }

            SettingsCard(title: "自动备份与一键回滚", icon: "clock.arrow.circlepath") {
                if store.backups.isEmpty {
                    Text("每次保存前会自动备份 squirrel.custom.yaml、default.custom.yaml 与 liur.custom.yaml。")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(store.backups, id: \.self) { bid in
                            HStack {
                                Image(systemName: "doc.badge.clock")
                                    .foregroundColor(.secondary)
                                Text(bid)
                                    .font(.callout.monospaced())
                                Spacer()
                                Button("恢复并部署") {
                                    store.restoreBackup(bid)
                                }
                                .controlSize(.small)
                            }
                            Divider().opacity(0.45)
                        }
                    }
                }
            }
        }
    }
}
