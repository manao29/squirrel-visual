import SwiftUI
import AppKit

enum NavTab: String, CaseIterable, Identifiable {
    case appearance
    case liur
    case candidate
    case deploy

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .appearance: return "paintpalette"
        case .liur: return "character.book.closed"
        case .candidate: return "list.number"
        case .deploy: return "gearshape"
        }
    }

    func title(_ lang: UILanguage) -> String {
        switch self {
        case .appearance: return lang.t("外观与主题", "外觀與主題")
        case .liur: return lang.t("虾米与显示", "蝦米與顯示")
        case .candidate: return lang.t("候选栏与方案", "候選欄與方案")
        case .deploy: return lang.t("常规与部署", "一般與部署")
        }
    }
}

private enum SnippyPalette {
    static let royalTop = Color(red: 0.19, green: 0.46, blue: 0.98)
    static let royalBottom = Color(red: 0.11, green: 0.35, blue: 0.88)
    static let royalAccent = Color(red: 0.13, green: 0.39, blue: 0.92)

    static let sidebarBg = Color(NSColor(name: nil) { app in
        app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.115, green: 0.122, blue: 0.138, alpha: 1.0)
            : NSColor(calibratedRed: 0.968, green: 0.973, blue: 0.982, alpha: 1.0)
    })

    static let canvasBg = Color(NSColor(name: nil) { app in
        app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.085, green: 0.092, blue: 0.105, alpha: 1.0)
            : NSColor(calibratedRed: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    })

    static let cardBg = Color(NSColor(name: nil) { app in
        app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.125, green: 0.133, blue: 0.150, alpha: 1.0)
            : NSColor(calibratedRed: 0.988, green: 0.990, blue: 0.995, alpha: 1.0)
    })

    static let selectedNavFill = Color(NSColor(name: nil) { app in
        app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.16, green: 0.30, blue: 0.56, alpha: 0.55)
            : NSColor(calibratedRed: 0.14, green: 0.42, blue: 0.96, alpha: 0.11)
    })

    static let selectedNavText = Color(NSColor(name: nil) { app in
        app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.52, green: 0.74, blue: 1.0, alpha: 1.0)
            : NSColor(calibratedRed: 0.10, green: 0.34, blue: 0.86, alpha: 1.0)
    })

    static let hairline = Color(NSColor(name: nil) { app in
        app.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor.white.withAlphaComponent(0.08)
            : NSColor.black.withAlphaComponent(0.075)
    })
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
            // MARK: Snippy-inspired Airy Minimalist Sidebar
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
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
                            .shadow(color: SnippyPalette.royalAccent.opacity(0.24), radius: 5, y: 2)
                        Image(systemName: "keyboard")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(store.L("鼠须管设置", "鼠鬚管設定"))
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("RimeControl")
                            .font(.system(size: 10.5))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 38)
                .padding(.bottom, 24)

                VStack(spacing: 8) {
                    ForEach(NavTab.allCases) { tab in
                        let selected = (store.selectedTab == tab)
                        Button {
                            store.selectedTab = tab
                        } label: {
                            HStack(spacing: 11) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 13.5, weight: selected ? .semibold : .regular))
                                    .foregroundColor(selected ? SnippyPalette.selectedNavText : .secondary)
                                    .frame(width: 20)
                                Text(tab.title(store.uiLanguage))
                                    .font(.system(size: 13, weight: selected ? .semibold : .regular))
                                    .foregroundColor(selected ? SnippyPalette.selectedNavText : .primary)
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9.5)
                            .background(
                                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                                    .fill(selected ? SnippyPalette.selectedNavFill : Color.clear)
                            )
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)

                Spacer()

                // Quiet Sidebar Footer + Minimal Single-Character 简/繁 Toggle
                VStack(alignment: .leading, spacing: 4) {
                    Rectangle()
                        .fill(SnippyPalette.hairline)
                        .frame(height: 1)
                        .padding(.bottom, 6)

                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.green.opacity(0.85))
                            .frame(width: 6, height: 6)
                        Text(store.activeSchema)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Spacer()
                        Button {
                            store.setUILanguage(store.uiLanguage.isTraditional ? .zhHans : .zhHant)
                        } label: {
                            Text(store.uiLanguage.isTraditional ? "繁" : "简")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(SnippyPalette.selectedNavText)
                                .frame(width: 24, height: 22)
                                .background(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .fill(SnippyPalette.selectedNavFill)
                                )
                        }
                        .buttonStyle(.plain)
                        .help(store.L("点击切换为繁體中文界面", "點擊切換為简体中文介面"))
                    }

                    Text(store.activeLightTheme?.name ?? store.style.lightScheme)
                        .font(.system(size: 10.5))
                        .foregroundColor(.secondary.opacity(0.85))
                        .lineLimit(1)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
            .frame(width: 208)
            .background(SnippyPalette.sidebarBg)

            Rectangle()
                .fill(SnippyPalette.hairline)
                .frame(width: 1)

            // MARK: Right Preferences Canvas
            VStack(spacing: 0) {
                CandidatePreviewCard(store: store)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                Rectangle()
                    .fill(SnippyPalette.hairline)
                    .frame(height: 1)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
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
                    .padding(20)
                }

                Rectangle()
                    .fill(SnippyPalette.hairline)
                    .frame(height: 1)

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

                    Button(store.L("重新加载", "重新載入")) {
                        store.reloadFromDisk()
                    }
                    .controlSize(.regular)
                    .disabled(store.isBusy)

                    Button(store.L("仅保存", "僅儲存")) {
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
                            Text(store.L("保存并重新部署", "儲存並重新部署"))
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(SnippyPalette.royalAccent)
                    .controlSize(.regular)
                    .disabled(store.isBusy)
                    .keyboardShortcut("s", modifiers: .command)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(SnippyPalette.canvasBg)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SnippyPalette.canvasBg)
        }
        .frame(minWidth: 880, minHeight: 640)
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
            ("配置", "設定"),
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
                Text(store.L(
                    "字号 \(store.style.fontPoint)pt · 圆角 \(store.style.cornerRadius)/\(store.style.hilitedCornerRadius) · 阴影 \(store.style.shadowSize)",
                    "字級 \(store.style.fontPoint)pt · 圓角 \(store.style.cornerRadius)/\(store.style.hilitedCornerRadius) · 陰影 \(store.style.shadowSize)"
                ))
                    .font(.system(size: 10.5))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                Text(store.L("实际留白 \(Int(edgeInsetW))×\(Int(edgeInsetH))pt", "實際留白 \(Int(edgeInsetW))×\(Int(edgeInsetH))pt"))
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
            SettingsCard(title: store.L("主题切换", "主題切換"), icon: "sparkles.rectangle.stack") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(store.L("浅色模式主题", "淺色模式主題")).font(.caption).foregroundColor(.secondary)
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
                            Text(store.L("深色模式主题", "深色模式主題")).font(.caption).foregroundColor(.secondary)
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

                        Button(store.L("深色同步浅色", "深色同步淺色")) {
                            store.style.darkScheme = store.style.lightScheme
                            store.markDirty()
                        }
                        .padding(.top, 16)
                    }

                    TextField(store.L("搜索主题名称或 ID...", "搜尋主題名稱或 ID..."), text: $themeSearch)
                        .textFieldStyle(.roundedBorder)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 168), spacing: 10)], spacing: 10) {
                        ForEach(filteredThemes) { t in
                            ThemeSwatchCard(
                                theme: t,
                                isLightSelected: store.style.lightScheme == t.id,
                                isDarkSelected: store.style.darkScheme == t.id,
                                lang: store.uiLanguage
                            ) {
                                store.style.lightScheme = t.id
                                store.syncStyleFromTheme(t.id)
                            }
                        }
                    }
                }
            }

            SettingsCard(title: store.L("候选条排版与阴影微调", "候選欄排版與陰影微調"), icon: "slider.horizontal.3") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Toggle(store.L("同步覆盖到当前浅色主题 (\(store.style.lightScheme))", "同步套用到目前淺色主題 (\(store.style.lightScheme))"), isOn: $store.applyStyleToActiveTheme)
                            .font(.callout.weight(.medium))
                        Spacer()
                        Button {
                            store.resetActiveThemeToDefault()
                        } label: {
                            Label(store.L("恢复此主题默认", "還原此主題預設"), systemImage: "arrow.counterclockwise")
                                .font(.caption)
                        }
                        .controlSize(.small)
                        .disabled(store.isBusy)
                        .help(store.L("将当前主题的尺寸、圆角、边距、阴影等恢复到出厂最佳预设", "將目前主題的尺寸、圓角、邊距、陰影等還原至出廠最佳預設"))
                    }

                    HStack(spacing: 16) {
                        Picker("", selection: Binding(
                            get: { store.style.candidateListLayout },
                            set: { store.style.candidateListLayout = $0; store.markDirty() }
                        )) {
                            Text(store.L("横排 (linear)", "橫排 (linear)")).tag("linear")
                            Text(store.L("竖排 (stacked)", "直排 (stacked)")).tag("stacked")
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 200)

                        Toggle(store.L("行内嵌入编码", "行內嵌入編碼"), isOn: Binding(
                            get: { store.style.inlinePreedit },
                            set: { store.style.inlinePreedit = $0; store.markDirty() }
                        ))

                        Toggle(store.L("翻页箭头", "翻頁箭頭"), isOn: Binding(
                            get: { store.style.showPaging },
                            set: { store.style.showPaging = $0; store.markDirty() }
                        ))
                    }

                    HStack(spacing: 16) {
                        Toggle(store.L("窗口毛玻璃半透明 (translucency)", "視窗毛玻璃半透明 (translucency)"), isOn: Binding(
                            get: { store.style.translucency },
                            set: { store.style.translucency = $0; store.markDirty() }
                        ))

                        Picker(store.L("切换状态提示浮窗", "切換狀態提示浮窗"), selection: Binding(
                            get: { store.style.showNotificationsWhen },
                            set: { store.style.showNotificationsWhen = $0; store.markDirty() }
                        )) {
                            Text(store.L("适时 (appropriate)", "適時 (appropriate)")).tag("appropriate")
                            Text(store.L("总是 (always)", "總是 (always)")).tag("always")
                            Text(store.L("从不 (never)", "從不 (never)")).tag("never")
                        }
                        .frame(width: 250)
                    }

                    Divider().opacity(0.45)

                    VStack(spacing: 9) {
                        sliderRow(store.L("选中项悬浮阴影 (shadow_size)", "選中項懸浮陰影 (shadow_size)"), value: Binding(
                            get: { store.style.shadowSize },
                            set: { store.style.shadowSize = $0; store.markDirty() }
                        ), range: 0...12)

                        Text(store.L(
                            "说明：Squirrel 原生阴影为柔和黑影+细描边；外框圆角 (corner_radius) 会与边距叠加，直接影响候选条留白大小。",
                            "說明：Squirrel 原生陰影為柔和黑影＋細描邊；外框圓角 (corner_radius) 會與邊距疊加，直接影響候選欄留白大小。"
                        ))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: 18) {
                            sliderRow(store.L("外框圆角 (corner_radius)", "外框圓角 (corner_radius)"), value: Binding(
                                get: { store.style.cornerRadius },
                                set: { store.style.cornerRadius = $0; store.markDirty() }
                            ), range: 0...20)

                            sliderRow(store.L("选中圆角 (hilited_corner)", "選中圓角 (hilited_corner)"), value: Binding(
                                get: { store.style.hilitedCornerRadius },
                                set: { store.style.hilitedCornerRadius = $0; store.markDirty() }
                            ), range: 0...20)
                        }

                        HStack(spacing: 18) {
                            sliderRow(store.L("上下边距 (border_height)", "上下邊距 (border_height)"), value: Binding(
                                get: { store.style.borderHeight },
                                set: { store.style.borderHeight = $0; store.markDirty() }
                            ), range: -4...14)

                            sliderRow(store.L("左右边距 (border_width)", "左右邊距 (border_width)"), value: Binding(
                                get: { store.style.borderWidth },
                                set: { store.style.borderWidth = $0; store.markDirty() }
                            ), range: -4...16)
                        }

                        HStack(spacing: 18) {
                            sliderRow(store.L("候选字号 (font_point)", "候選字級 (font_point)"), value: Binding(
                                get: { store.style.fontPoint },
                                set: { store.style.fontPoint = $0; store.markDirty() }
                            ), range: 12...26)

                            sliderRow(store.L("序号字号 (label_font)", "序號字級 (label_font)"), value: Binding(
                                get: { store.style.labelFontPoint },
                                set: { store.style.labelFontPoint = $0; store.markDirty() }
                            ), range: 9...18)
                        }
                    }

                    Divider().opacity(0.45)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(store.L("候选词显示格式 (candidate_format)", "候選詞顯示格式 (candidate_format)")).font(.caption).foregroundColor(.secondary)
                        HStack {
                            TextField("", text: Binding(
                                get: { store.style.candidateFormat },
                                set: { store.style.candidateFormat = $0; store.markDirty() }
                            ))
                            .textFieldStyle(.roundedBorder)
                            .font(.system(.body, design: .monospaced))

                            Button(store.L("标准含注释", "標準含註釋")) { store.style.candidateFormat = "[label] [candidate] [comment]"; store.markDirty() }
                            Button(store.L("极简隐藏注释", "極簡隱藏註釋")) { store.style.candidateFormat = "[label] [candidate]"; store.markDirty() }
                            Button(store.L("紧凑 %c %@", "緊湊 %c %@")) { store.style.candidateFormat = "%c %@"; store.markDirty() }
                        }
                        Text(store.L(
                            "提示：选择「极简隐藏注释」会从皮肤层全局隐藏所有注释（含繁体提示与反查码）。",
                            "提示：選擇「極簡隱藏註釋」會從外觀層全域隱藏所有註釋（含繁體提示與反查碼）。"
                        ))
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
    let lang: UILanguage
    let onSelect: () -> Void

    var body: some View {
        let bg = Color.fromSquirrelHex(theme.backColor, fallback: .white)
        let hi = Color.fromSquirrelHex(theme.hilitedCandidateBackColor, fallback: .blue)
        let hiTxt = Color.fromSquirrelHex(theme.hilitedCandidateTextColor, fallback: .white)
        let txt = Color.fromSquirrelHex(theme.candidateTextColor, fallback: .black)

        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Text(lang.t("1 简", "1 簡"))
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
                        Text(lang.t("浅", "淺")).font(.system(size: 9.5, weight: .bold))
                            .foregroundColor(SnippyPalette.royalAccent)
                            .padding(.horizontal, 5).padding(.vertical, 1)
                            .background(Capsule().fill(SnippyPalette.selectedNavFill))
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
                    .fill(isLightSelected ? SnippyPalette.selectedNavFill : SnippyPalette.canvasBg)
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
            SettingsCard(title: store.L("简体模式下的繁体提示 (simplifier/tips)", "簡體模式下的繁體提示 (simplifier/tips)"), icon: "textformat.abc") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("", selection: Binding(
                        get: { store.liur.simplifierTips },
                        set: { store.liur.simplifierTips = $0; store.markDirty() }
                    )) {
                        Text(store.L("关闭繁体显示 (none)", "關閉繁體顯示 (none)")).tag("none")
                        Text(store.L("仅单字显示繁体 (char)", "僅單字顯示繁體 (char)")).tag("char")
                        Text(store.L("全部显示繁体 (all)", "全部顯示繁體 (all)")).tag("all")
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)

                    Text(store.L(
                        "对应 liur.custom.yaml 中的 simplifier/tips。切换为「关闭繁体显示」后，打字时候选词旁不再附加传统汉字注释。",
                        "對應 liur.custom.yaml 中的 simplifier/tips。切換為「關閉繁體顯示」後，打字時候選詞旁不再附加傳統漢字註釋。"
                    ))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            SettingsCard(title: store.L("虾米输入法默认开关 (liur.custom.yaml)", "蝦米輸入法預設開關 (liur.custom.yaml)"), icon: "switch.2") {
                VStack(alignment: .leading, spacing: 11) {
                    Toggle(store.L("默认输出简体中文 (simplification · 快捷键 Control+.)", "預設輸出簡體中文 (simplification · 快捷鍵 Control+.)"), isOn: Binding(
                        get: { store.liur.simplificationDefault },
                        set: { store.liur.simplificationDefault = $0; store.markDirty() }
                    ))

                    Toggle(store.L("开启逐码补全提示 (translator/enable_completion)", "開啟逐碼補全提示 (translator/enable_completion)"), isOn: Binding(
                        get: { store.liur.enableCompletion },
                        set: { store.liur.enableCompletion = $0; store.markDirty() }
                    ))

                    Toggle(store.L("默认开启无虾米字码反查 (liu_w2c · 快捷键 Control+')", "預設開啟嘸蝦米字碼反查 (liu_w2c · 快捷鍵 Control+')"), isOn: Binding(
                        get: { store.liur.liuW2cDefault },
                        set: { store.liur.liuW2cDefault = $0; store.markDirty() }
                    ))

                    Toggle(store.L("默认启用扩充字集 (extended_charset · 快捷键 Control+/)", "預設啟用擴充字集 (extended_charset · 快捷鍵 Control+/)"), isOn: Binding(
                        get: { store.liur.extendedCharsetDefault },
                        set: { store.liur.extendedCharsetDefault = $0; store.markDirty() }
                    ))

                    Toggle(store.L("拼音/注音反查启用台湾用语转换 (zh_tw)", "拼音/注音反查啟用臺灣用語轉換 (zh_tw)"), isOn: Binding(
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
            SettingsCard(title: store.L("候选栏全局参数 (default.custom.yaml)", "候選欄全域參數 (default.custom.yaml)"), icon: "list.number") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(store.L("每页候选词个数 (menu/page_size)", "每頁候選詞個數 (menu/page_size)"))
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
                        Text(store.L("重码选择键 (alternative_select_keys)", "重碼選擇鍵 (alternative_select_keys)"))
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
                        asciiKeyPicker(store.L("左 Shift", "左 Shift"), value: Binding(
                            get: { store.defaults.shiftLBehavior },
                            set: { store.defaults.shiftLBehavior = $0; store.markDirty() }
                        ))
                        asciiKeyPicker(store.L("右 Shift", "右 Shift"), value: Binding(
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

            SettingsCard(title: store.L("已启用输入方案 (schema_list)", "已啟用輸入方案 (schema_list)"), icon: "checklist") {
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

            SettingsCard(title: store.L("内置实时快捷键速查", "內建即時快捷鍵速查"), icon: "command") {
                VStack(alignment: .leading, spacing: 6) {
                    shortcutRow("Control + `", store.L("打开方案选单（实时切换方案与开关）", "開啟方案選單（即時切換方案與開關）"))
                    shortcutRow("Control + .", store.L("实时切换 简体 / 繁體", "即時切換 簡體 / 繁體"))
                    shortcutRow("Control + '", store.L("实时切换 无虾米字码反查", "即時切換 嘸蝦米字碼反查"))
                    shortcutRow("Control + /", store.L("实时切换 常用 / 扩充字集", "即時切換 常用 / 擴充字集"))
                    shortcutRow("Shift + Space", store.L("实时切换 半角 / 全角", "即時切換 半形 / 全形"))
                }
            }
        }
    }

    private func asciiKeyPicker(_ title: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundColor(.secondary)
            Picker("", selection: value) {
                Text(store.L("不处理 (noop)", "不處理 (noop)")).tag("noop")
                Text(store.L("清码切英文 (clear)", "清碼切英文 (clear)")).tag("clear")
                Text(store.L("上屏编码 (commit_code)", "上屏編碼 (commit_code)")).tag("commit_code")
                Text(store.L("上屏候选 (commit_text)", "上屏候選 (commit_text)")).tag("commit_text")
                Text(store.L("临时英文 (inline_ascii)", "臨時英文 (inline_ascii)")).tag("inline_ascii")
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

// MARK: - Tab 4: General, Language, Deploy & Backup

struct DeployBackupSection: View {
    @ObservedObject var store: ConfigStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SettingsCard(title: store.L("界面语言（面板与右上角输入法菜单）", "介面語言（面板與右上角輸入法選單）"), icon: "globe") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("", selection: Binding(
                        get: { store.uiLanguage },
                        set: { store.setUILanguage($0) }
                    )) {
                        Text(store.L("跟随系统", "跟隨系統")).tag(UILanguage.auto)
                        Text("简体中文").tag(UILanguage.zhHans)
                        Text("繁體中文").tag(UILanguage.zhHant)
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 360)

                    Text(store.L(
                        "切换后立即生效：本配置面板与屏幕右上角鼠须管输入法菜单（重新部署、同步用户数据、日志、用户设定等）将同步切换为所选语言。",
                        "切換後立即生效：本設定面板與螢幕右上角鼠鬚管輸入法選單（重新部署、同步用戶資料、日誌、用戶設定等）將同步切換為所選語言。"
                    ))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            SettingsCard(title: store.L("鼠须管运维操作", "鼠鬚管維運操作"), icon: "wrench.and.screwdriver") {
                HStack(spacing: 10) {
                    Button {
                        store.deploySquirrel()
                    } label: {
                        Label(store.L("立即重新部署", "立即重新部署"), systemImage: "arrow.triangle.2.circlepath")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(SnippyPalette.royalAccent)
                    .disabled(store.isBusy)

                    Button {
                        store.syncUserData()
                    } label: {
                        Label(store.L("同步用户资料", "同步用戶資料"), systemImage: "icloud.and.arrow.up")
                    }
                    .disabled(store.isBusy)

                    Button {
                        store.openRimeDirectory()
                    } label: {
                        Label(store.L("打开 Rime 目录", "開啟 Rime 目錄"), systemImage: "folder")
                    }

                    Button {
                        store.resetAllThemesToDefault()
                    } label: {
                        Label(store.L("恢复全部主题默认", "還原全部主題預設"), systemImage: "arrow.counterclockwise")
                    }
                    .disabled(store.isBusy)
                }
            }

            SettingsCard(title: store.L("自动备份与一键回滚", "自動備份與一鍵還原"), icon: "clock.arrow.circlepath") {
                if store.backups.isEmpty {
                    Text(store.L(
                        "每次保存前会自动备份 squirrel.custom.yaml、default.custom.yaml 与 liur.custom.yaml。",
                        "每次儲存前會自動備份 squirrel.custom.yaml、default.custom.yaml 與 liur.custom.yaml。"
                    ))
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
                                Button(store.L("恢复并部署", "還原並部署")) {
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
