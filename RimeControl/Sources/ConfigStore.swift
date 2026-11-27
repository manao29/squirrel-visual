import Foundation
import SwiftUI
import AppKit

@MainActor
final class ConfigStore: ObservableObject {
    @Published var rimeDir: String
    @Published var activeSchema: String = "liur"
    @Published var style = SquirrelStyleConfig(
        lightScheme: "snippy_royal",
        darkScheme: "clear_stream",
        candidateListLayout: "linear",
        candidateFormat: "%c %@",
        inlinePreedit: true,
        fontFace: "PingFangSC-Medium",
        fontPoint: 17,
        labelFontPoint: 12,
        cornerRadius: 10,
        hilitedCornerRadius: 8,
        borderHeight: 2,
        borderWidth: 4,
        shadowSize: 6,
        translucency: false,
        showPaging: false,
        showNotificationsWhen: "appropriate"
    )
    @Published var themes: [ThemeInfo] = []
    @Published var liur = LiurConfig(
        enableCompletion: true,
        simplifierTips: "all",
        liuW2cDefault: false,
        extendedCharsetDefault: false,
        simplificationDefault: true,
        zhTwDefault: false
    )
    @Published var defaults = DefaultsConfig(
        pageSize: 5,
        alternativeSelectKeys: "0123456789",
        enabledSchemas: ["liur"],
        availableSchemas: [],
        shiftLBehavior: "clear",
        shiftRBehavior: "clear",
        capsLockBehavior: "noop"
    )
    @Published var backups: [String] = []
    @Published var applyStyleToActiveTheme: Bool = true
    @Published var selectedTab: NavTab = .appearance
    @Published var themeSearch: String = ""
    @Published var uiLanguage: UILanguage = .auto
    @Published var statusMessage: String = ""
    @Published var isError: Bool = false
    @Published var isBusy: Bool = false
    @Published var hasUnsavedChanges: Bool = false

    func L(_ hans: String, _ hant: String) -> String {
        uiLanguage.t(hans, hant)
    }

    func setUILanguage(_ lang: UILanguage) {
        uiLanguage = lang
        lang.save(to: rimeDir)
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name("SquirrelUILanguageChangedNotification"),
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )
        setStatus(
            lang.t("界面语言已切换（鼠须管右上角菜单已同步生效）", "介面語言已切換（鼠鬚管右上角選單已同步生效）"),
            error: false
        )
        onStateChanged?()
    }

    private var savedSnapshot: (SquirrelStyleConfig, LiurConfig, DefaultsConfig)?
    var onStateChanged: (() -> Void)?

    private var squirrelBin: String {
        // When embedded inside Squirrel.app/Contents/Helpers/RimeControl.app, use parent Squirrel binary first
        let parentSquirrel = Bundle.main.bundleURL
            .deletingLastPathComponent() // Helpers
            .deletingLastPathComponent() // Contents
            .appendingPathComponent("MacOS/Squirrel").path
        if FileManager.default.isExecutableFile(atPath: parentSquirrel) {
            return parentSquirrel
        }
        let userInstalled = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel").path
        if FileManager.default.isExecutableFile(atPath: userInstalled) {
            return userInstalled
        }
        return "/Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel"
    }

    init(rimeDir: String = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Rime").path) {
        self.rimeDir = rimeDir
        self.uiLanguage = UILanguage.load(from: rimeDir)
        self.statusMessage = self.uiLanguage.t("配置已加载", "設定已載入")
        reloadFromDisk()
    }

    private var bridgeScriptPath: String {
        if let bundled = Bundle.main.path(forResource: "rime_config_bridge", ofType: "rb") {
            return bundled
        }
        return (rimeDir as NSString).appendingPathComponent("tools/RimeControl/Scripts/rime_config_bridge.rb")
    }

    var activeLightTheme: ThemeInfo? {
        themes.first { $0.id == style.lightScheme }
    }

    func syncStyleFromTheme(_ themeId: String) {
        guard let t = themes.first(where: { $0.id == themeId }) else { return }
        if let v = t.layout { style.candidateListLayout = v }
        if let v = t.candidateFormat { style.candidateFormat = v }
        if let v = t.inlinePreedit { style.inlinePreedit = v }
        if let v = t.fontFace { style.fontFace = v }
        if let v = t.fontPoint { style.fontPoint = v }
        if let v = t.labelFontPoint { style.labelFontPoint = v }
        if let v = t.cornerRadius { style.cornerRadius = v }
        if let v = t.hilitedCornerRadius { style.hilitedCornerRadius = v }
        if let v = t.borderHeight { style.borderHeight = v }
        if let v = t.borderWidth { style.borderWidth = v }
        if let v = t.shadowSize { style.shadowSize = v } else { style.shadowSize = 0 }
        if let v = t.translucency { style.translucency = v } else { style.translucency = false }
        if let v = t.showPaging { style.showPaging = v } else { style.showPaging = false }
        markDirty()
    }

    func markDirty() {
        guard let snap = savedSnapshot else {
            hasUnsavedChanges = true
            return
        }
        hasUnsavedChanges = (snap.0 != style || snap.1 != liur || snap.2 != defaults)
    }

    func reloadFromDisk() {
        let res = runProcess("/usr/bin/ruby", arguments: [bridgeScriptPath, "read", rimeDir], stdinData: nil)
        guard res.exitCode == 0, let data = res.stdout.data(using: .utf8) else {
            setStatus("读取配置失败：\(res.stderr)", error: true)
            return
        }
        do {
            let decoded = try JSONDecoder().decode(RimeStatePayload.self, from: data)
            self.activeSchema = decoded.activeSchema
            self.style = decoded.style
            self.themes = decoded.themes
            self.liur = decoded.liur
            self.defaults = decoded.defaults
            self.backups = decoded.backups
            // Sync displayed style parameters from active light theme if defined
            if let t = decoded.themes.first(where: { $0.id == decoded.style.lightScheme }) {
                if let v = t.shadowSize { self.style.shadowSize = v }
                if let v = t.cornerRadius { self.style.cornerRadius = v }
                if let v = t.hilitedCornerRadius { self.style.hilitedCornerRadius = v }
                if let v = t.borderHeight { self.style.borderHeight = v }
                if let v = t.borderWidth { self.style.borderWidth = v }
                if let v = t.layout { self.style.candidateListLayout = v }
                if let v = t.inlinePreedit { self.style.inlinePreedit = v }
                if let v = t.fontFace { self.style.fontFace = v }
                if let v = t.fontPoint { self.style.fontPoint = v }
                if let v = t.labelFontPoint { self.style.labelFontPoint = v }
                if let v = t.candidateFormat { self.style.candidateFormat = v }
                if let v = t.translucency { self.style.translucency = v }
                if let v = t.showPaging { self.style.showPaging = v }
            }
            self.savedSnapshot = (self.style, self.liur, self.defaults)
            self.hasUnsavedChanges = false
            setStatus(L("已读取最新配置（共 \(decoded.themes.count) 套主题）", "已讀取最新設定（共 \(decoded.themes.count) 套主題）"), error: false)
            onStateChanged?()
        } catch {
            setStatus(L("解析配置失败：\(error.localizedDescription)", "解析設定失敗：\(error.localizedDescription)"), error: true)
        }
    }

    @discardableResult
    func saveOnly(applyToTheme: Bool? = nil) -> Bool {
        let payload = WritePayload(
            style: style,
            liur: liur,
            defaults: defaults,
            applyStyleToActiveTheme: applyToTheme ?? applyStyleToActiveTheme
        )
        guard let jsonData = try? JSONEncoder().encode(payload) else {
            setStatus(L("序列化配置失败", "序列化設定失敗"), error: true)
            return false
        }
        let res = runProcess("/usr/bin/ruby", arguments: [bridgeScriptPath, "write", rimeDir], stdinData: jsonData)
        guard res.exitCode == 0,
              let data = res.stdout.data(using: .utf8),
              let resp = try? JSONDecoder().decode(WriteResponse.self, from: data),
              resp.ok else {
            let err = res.stderr.isEmpty ? res.stdout : res.stderr
            setStatus(L("保存失败：\(err)", "儲存失敗：\(err)"), error: true)
            return false
        }
        self.savedSnapshot = (self.style, self.liur, self.defaults)
        self.hasUnsavedChanges = false
        if let bid = resp.backupId {
            if !backups.contains(bid) { backups.insert(bid, at: 0) }
            setStatus(L("配置已保存（自动备份 \(bid)）", "設定已儲存（自動備份 \(bid)）"), error: false)
        } else {
            setStatus(L("配置已保存", "設定已儲存"), error: false)
        }
        onStateChanged?()
        return true
    }

    func deploySquirrel() {
        isBusy = true
        setStatus(L("正在通知鼠须管重新部署...", "正在通知鼠鬚管重新部署..."), error: false)
        let bin = squirrelBin
        let buildFile = (rimeDir as NSString).appendingPathComponent("build/squirrel.yaml")
        let beforeMod = (try? FileManager.default.attributesOfItem(atPath: buildFile)[.modificationDate] as? Date) ?? .distantPast

        // 1) Post immediate distributed notification from this live process so distnoted never drops it
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name("SquirrelReloadNotification"),
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            // 2) Also trigger CLI --reload if available (for compatibility with official Squirrel)
            if FileManager.default.isExecutableFile(atPath: bin) {
                _ = Self.runProcessSync(bin, arguments: ["--reload"], stdinData: nil)
            }

            // 3) Poll build/squirrel.yaml modification date up to 3.5s so we confirm deploy actually completed
            var updated = false
            for _ in 0..<28 {
                Thread.sleep(forTimeInterval: 0.125)
                if let afterMod = try? FileManager.default.attributesOfItem(atPath: buildFile)[.modificationDate] as? Date,
                   afterMod > beforeMod {
                    updated = true
                    break
                }
            }

            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isBusy = false
                self.reloadFromDisk()
                if updated {
                    self.setStatus(self.L("重新部署成功！新配置已实时生效", "重新部署成功！新設定已即時生效"), error: false)
                } else {
                    self.setStatus(self.L("已发送部署通知（若未刷新，请点击右上角鼠须管菜单「重新部署」）", "已發送部署通知（若未更新，請點擊右上角鼠鬚管選單「重新部署」）"), error: false)
                }
            }
        }
    }

    func resetActiveThemeToDefault() {
        let tid = style.lightScheme
        let res = runProcess("/usr/bin/ruby", arguments: [bridgeScriptPath, "reset_theme", rimeDir, tid], stdinData: nil)
        guard res.exitCode == 0 else {
            let err = res.stderr.isEmpty ? res.stdout : res.stderr
            setStatus(L("恢复默认失败：\(err)", "還原預設失敗：\(err)"), error: true)
            return
        }
        reloadFromDisk()
        deploySquirrel()
        setStatus(L("已将主题 \(tid) 恢复为最佳默认预设并重新部署", "已將主題 \(tid) 還原為最佳預設並重新部署"), error: false)
    }

    func resetAllThemesToDefault() {
        let res = runProcess("/usr/bin/ruby", arguments: [bridgeScriptPath, "reset_all_themes", rimeDir], stdinData: nil)
        guard res.exitCode == 0 else {
            let err = res.stderr.isEmpty ? res.stdout : res.stderr
            setStatus(L("恢复全部默认失败：\(err)", "還原全部預設失敗：\(err)"), error: true)
            return
        }
        reloadFromDisk()
        deploySquirrel()
        setStatus(L("已将全部主题恢复为最佳默认预设并重新部署", "已將全部主題還原為最佳預設並重新部署"), error: false)
    }

    func saveAndDeploy(applyToTheme: Bool? = nil) {
        guard saveOnly(applyToTheme: applyToTheme) else { return }
        deploySquirrel()
    }

    func syncUserData() {
        isBusy = true
        setStatus(L("正在同步用户资料...", "正在同步用戶資料..."), error: false)
        let bin = squirrelBin
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let res = Self.runProcessSync(bin, arguments: ["--sync"], stdinData: nil)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isBusy = false
                if res.exitCode == 0 {
                    self.setStatus(self.L("用户资料同步完成", "用戶資料同步完成"), error: false)
                } else {
                    self.setStatus(self.L("同步失败：\(res.stderr)", "同步失敗：\(res.stderr)"), error: true)
                }
            }
        }
    }

    func restoreBackup(_ backupId: String) {
        let res = runProcess("/usr/bin/ruby", arguments: [bridgeScriptPath, "restore", rimeDir, backupId], stdinData: nil)
        guard res.exitCode == 0 else {
            setStatus(L("恢复备份失败：\(res.stderr)", "還原備份失敗：\(res.stderr)"), error: true)
            return
        }
        reloadFromDisk()
        deploySquirrel()
        setStatus(L("已恢复备份 \(backupId) 并重新部署", "已還原備份 \(backupId) 並重新部署"), error: false)
    }

    func openRimeDirectory() {
        NSWorkspace.shared.open(URL(fileURLWithPath: rimeDir))
    }

    private func setStatus(_ msg: String, error: Bool) {
        statusMessage = msg
        isError = error
    }

    private func runProcess(_ launchPath: String, arguments: [String], stdinData: Data?) -> (exitCode: Int32, stdout: String, stderr: String) {
        Self.runProcessSync(launchPath, arguments: arguments, stdinData: stdinData)
    }

    nonisolated private static func runProcessSync(_ launchPath: String, arguments: [String], stdinData: Data?) -> (exitCode: Int32, stdout: String, stderr: String) {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: launchPath)
        proc.arguments = arguments

        let outPipe = Pipe()
        let errPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError = errPipe

        if let data = stdinData {
            let inPipe = Pipe()
            proc.standardInput = inPipe
            do {
                try proc.run()
                inPipe.fileHandleForWriting.write(data)
                inPipe.fileHandleForWriting.closeFile()
            } catch {
                return (-1, "", error.localizedDescription)
            }
        } else {
            do {
                try proc.run()
            } catch {
                return (-1, "", error.localizedDescription)
            }
        }

        let outData = outPipe.fileHandleForReading.readDataToEndOfFile()
        let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()

        return (
            proc.terminationStatus,
            String(data: outData, encoding: .utf8) ?? "",
            String(data: errData, encoding: .utf8) ?? ""
        )
    }
}
