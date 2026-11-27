import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var settingsWindow: NSWindow?
    private let store = ConfigStore()

    private var showMenuBarIcon: Bool {
        CommandLine.arguments.contains("--menubar") || CommandLine.arguments.contains("--menubar-only")
    }

    private func snapshotDirArg() -> String? {
        guard let idx = CommandLine.arguments.firstIndex(of: "--snapshot"),
              idx + 1 < CommandLine.arguments.count else { return nil }
        return CommandLine.arguments[idx + 1]
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let outDir = snapshotDirArg() {
            NSApp.setActivationPolicy(.accessory)
            renderSnapshots(to: outDir)
            return
        }
        if showMenuBarIcon {
            NSApp.setActivationPolicy(.accessory)
            setupStatusItem()
            store.onStateChanged = { [weak self] in
                self?.rebuildMenu()
            }
            rebuildMenu()
            if !CommandLine.arguments.contains("--menubar-only") {
                openSettingsWindow()
            }
        } else {
            // Default: clean macOS Preferences window with NO extra menu bar icon
            NSApp.setActivationPolicy(.regular)
            openSettingsWindow()
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        !showMenuBarIcon
    }

    private func renderSnapshots(to outDir: String) {
        try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
        store.style.lightScheme = "snippy_royal"
        store.syncStyleFromTheme("snippy_royal")
        store.hasUnsavedChanges = false
        store.statusMessage = "已读取最新配置（共 \(store.themes.count) 套主题）"

        let size = NSSize(width: 960, height: 680)
        let hosting = NSHostingController(rootView: SettingsView(store: store))
        let win = NSWindow(contentViewController: hosting)
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.styleMask = [.titled, .closable, .fullSizeContentView]
        win.setContentSize(size)
        win.appearance = NSAppearance(named: .aqua)
        win.setFrameOrigin(NSPoint(x: -5000, y: -5000))
        win.orderFront(nil)
        self.settingsWindow = win

        func capture(_ filename: String, completion: @escaping () -> Void) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                guard let contentView = win.contentView else { completion(); return }
                contentView.layoutSubtreeIfNeeded()
                let bounds = contentView.bounds
                let scale: CGFloat = 2.0
                guard let rep = NSBitmapImageRep(
                    bitmapDataPlanes: nil,
                    pixelsWide: Int(bounds.width * scale),
                    pixelsHigh: Int(bounds.height * scale),
                    bitsPerSample: 8,
                    samplesPerPixel: 4,
                    hasAlpha: true,
                    isPlanar: false,
                    colorSpaceName: .deviceRGB,
                    bytesPerRow: 0,
                    bitsPerPixel: 0
                ) else { completion(); return }
                rep.size = bounds.size
                contentView.cacheDisplay(in: bounds, to: rep)
                if let png = rep.representation(using: .png, properties: [:]) {
                    let url = URL(fileURLWithPath: outDir).appendingPathComponent(filename)
                    try? png.write(to: url)
                }
                completion()
            }
        }

        store.uiLanguage = .zhHans
        store.statusMessage = "已读取最新配置（共 \(store.themes.count) 套主题）"
        store.selectedTab = .appearance
        capture("rimecontrol-themes.png") {
            self.store.uiLanguage = .zhHant
            self.store.statusMessage = "已讀取最新設定（共 \(self.store.themes.count) 套主題）"
            self.store.selectedTab = .deploy
            capture("rimecontrol-hant.png") {
                self.store.uiLanguage = .zhHans
                self.store.statusMessage = "已读取最新配置（共 \(self.store.themes.count) 套主题）"
                self.store.selectedTab = .liur
                capture("rimecontrol-switches.png") {
                    NSApp.terminate(nil)
                }
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettingsWindow()
        return true
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let btn = statusItem.button {
            if let img = NSImage(systemSymbolName: "keyboard.badge.ellipsis", accessibilityDescription: "Rime 可视化配置") {
                img.isTemplate = true
                btn.image = img
                btn.imagePosition = .imageOnly
            }
            btn.title = ""
            btn.toolTip = "Rime / 鼠须管可视化配置中心"
        }
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        let header = NSMenuItem(title: "鼠须管可视化配置中心", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)

        let openItem = NSMenuItem(title: "打开可视化配置面板...", action: #selector(openSettingsWindow), keyEquivalent: ",")
        openItem.target = self
        menu.addItem(openItem)

        menu.addItem(.separator())

        // Quick Light Theme Submenu
        let lightMenuItem = NSMenuItem(title: "浅色主题：\(store.activeLightTheme?.name ?? store.style.lightScheme)", action: nil, keyEquivalent: "")
        let lightSub = NSMenu()
        for t in store.themes {
            let item = NSMenuItem(title: "\(t.name)  (\(t.id))", action: #selector(selectLightTheme(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = t.id
            item.state = (t.id == store.style.lightScheme) ? .on : .off
            lightSub.addItem(item)
        }
        lightMenuItem.submenu = lightSub
        menu.addItem(lightMenuItem)

        // Quick Dark Theme Submenu
        let darkName = store.themes.first(where: { $0.id == store.style.darkScheme })?.name ?? store.style.darkScheme
        let darkMenuItem = NSMenuItem(title: "深色主题：\(darkName)", action: nil, keyEquivalent: "")
        let darkSub = NSMenu()
        for t in store.themes {
            let item = NSMenuItem(title: "\(t.name)  (\(t.id))", action: #selector(selectDarkTheme(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = t.id
            item.state = (t.id == store.style.darkScheme) ? .on : .off
            darkSub.addItem(item)
        }
        darkMenuItem.submenu = darkSub
        menu.addItem(darkMenuItem)

        menu.addItem(.separator())

        // Quick Liur Switches
        let liurMenuItem = NSMenuItem(title: "虾米显示与默认开关", action: nil, keyEquivalent: "")
        let liurSub = NSMenu()

        let simpItem = NSMenuItem(title: "默认简体输出 (simplification)", action: #selector(toggleSimplification), keyEquivalent: "")
        simpItem.target = self
        simpItem.state = store.liur.simplificationDefault ? .on : .off
        liurSub.addItem(simpItem)

        let tipsNone = NSMenuItem(title: "繁体提示：关闭 (none)", action: #selector(setTips(_:)), keyEquivalent: "")
        tipsNone.target = self
        tipsNone.representedObject = "none"
        tipsNone.state = (store.liur.simplifierTips == "none") ? .on : .off
        liurSub.addItem(tipsNone)

        let tipsChar = NSMenuItem(title: "繁体提示：仅单字 (char)", action: #selector(setTips(_:)), keyEquivalent: "")
        tipsChar.target = self
        tipsChar.representedObject = "char"
        tipsChar.state = (store.liur.simplifierTips == "char") ? .on : .off
        liurSub.addItem(tipsChar)

        let tipsAll = NSMenuItem(title: "繁体提示：全部显示 (all)", action: #selector(setTips(_:)), keyEquivalent: "")
        tipsAll.target = self
        tipsAll.representedObject = "all"
        tipsAll.state = (store.liur.simplifierTips == "all") ? .on : .off
        liurSub.addItem(tipsAll)

        liurSub.addItem(.separator())

        let compItem = NSMenuItem(title: "逐码补全提示 (enable_completion)", action: #selector(toggleCompletion), keyEquivalent: "")
        compItem.target = self
        compItem.state = store.liur.enableCompletion ? .on : .off
        liurSub.addItem(compItem)

        let w2cItem = NSMenuItem(title: "默认开启字码反查 (liu_w2c)", action: #selector(toggleW2c), keyEquivalent: "")
        w2cItem.target = self
        w2cItem.state = store.liur.liuW2cDefault ? .on : .off
        liurSub.addItem(w2cItem)

        let extItem = NSMenuItem(title: "默认扩充字集 (extended_charset)", action: #selector(toggleExtCharset), keyEquivalent: "")
        extItem.target = self
        extItem.state = store.liur.extendedCharsetDefault ? .on : .off
        liurSub.addItem(extItem)

        liurMenuItem.submenu = liurSub
        menu.addItem(liurMenuItem)

        // Page Size Submenu
        let pageMenuItem = NSMenuItem(title: "每页候选词个数：\(store.defaults.pageSize)", action: nil, keyEquivalent: "")
        let pageSub = NSMenu()
        for n in 3...9 {
            let item = NSMenuItem(title: "\(n) 个候选词", action: #selector(selectPageSize(_:)), keyEquivalent: "")
            item.target = self
            item.tag = n
            item.state = (store.defaults.pageSize == n) ? .on : .off
            pageSub.addItem(item)
        }
        pageMenuItem.submenu = pageSub
        menu.addItem(pageMenuItem)

        menu.addItem(.separator())

        let deployItem = NSMenuItem(title: "重新部署鼠须管 (Deploy)", action: #selector(deployNow), keyEquivalent: "r")
        deployItem.target = self
        menu.addItem(deployItem)

        let syncItem = NSMenuItem(title: "同步用户资料 (Sync)", action: #selector(syncNow), keyEquivalent: "")
        syncItem.target = self
        menu.addItem(syncItem)

        let dirItem = NSMenuItem(title: "打开 Rime 配置目录", action: #selector(openDir), keyEquivalent: "")
        dirItem.target = self
        menu.addItem(dirItem)

        let revealAppItem = NSMenuItem(title: "在 Finder 中定位 RimeControl.app", action: #selector(revealApp), keyEquivalent: "")
        revealAppItem.target = self
        menu.addItem(revealAppItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "退出 RimeControl", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc func openSettingsWindow() {
        if let win = settingsWindow {
            win.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        let hosting = NSHostingController(rootView: SettingsView(store: store))
        let win = NSWindow(contentViewController: hosting)
        win.title = "RimeControl · 鼠须管可视化配置中心"
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        win.setContentSize(NSSize(width: 920, height: 670))
        win.center()
        win.isReleasedWhenClosed = false
        self.settingsWindow = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func selectLightTheme(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        store.style.lightScheme = id
        store.syncStyleFromTheme(id)
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func selectDarkTheme(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        store.style.darkScheme = id
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func toggleSimplification() {
        store.liur.simplificationDefault.toggle()
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func setTips(_ sender: NSMenuItem) {
        guard let v = sender.representedObject as? String else { return }
        store.liur.simplifierTips = v
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func toggleCompletion() {
        store.liur.enableCompletion.toggle()
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func toggleW2c() {
        store.liur.liuW2cDefault.toggle()
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func toggleExtCharset() {
        store.liur.extendedCharsetDefault.toggle()
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func selectPageSize(_ sender: NSMenuItem) {
        store.defaults.pageSize = sender.tag
        store.saveAndDeploy(applyToTheme: false)
    }

    @objc private func deployNow() {
        store.deploySquirrel()
    }

    @objc private func syncNow() {
        store.syncUserData()
    }

    @objc private func openDir() {
        store.openRimeDirectory()
    }

    @objc private func revealApp() {
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.run()
}
