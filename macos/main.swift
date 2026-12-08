import Cocoa
import WebKit

class DesktopWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var windows: [DesktopWindow] = []
    var webViews: [WKWebView] = []
    var statusItem: NSStatusItem!
    var isPaused = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupMenuBar()
        buildWindows()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "🐠"
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Pause Aquarium", action: #selector(togglePause(_:)), keyEquivalent: "p"))
        menu.addItem(NSMenuItem(title: "Reload", action: #selector(reloadAll), keyEquivalent: "r"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Living Aquarium", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    func buildWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
        webViews.removeAll()

        guard let htmlURL = Bundle.main.url(forResource: "Aquarium_Wallpaper", withExtension: "html") else {
            NSLog("Aquarium_Wallpaper.html not found in app bundle.")
            return
        }

        let desktopLevel = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))

        for screen in NSScreen.screens {
            let win = DesktopWindow(
                contentRect: screen.frame,
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            win.setFrame(screen.frame, display: true)
            win.level = desktopLevel
            win.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            win.isOpaque = true
            win.backgroundColor = NSColor(calibratedRed: 0.015, green: 0.08, blue: 0.14, alpha: 1.0)
            win.ignoresMouseEvents = true
            win.hasShadow = false

            let config = WKWebViewConfiguration()
            let webView = WKWebView(frame: win.contentView!.bounds, configuration: config)
            webView.autoresizingMask = [.width, .height]
            webView.setValue(false, forKey: "drawsBackground")
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())

            win.contentView?.addSubview(webView)
            win.orderBack(nil)
            windows.append(win)
            webViews.append(webView)
        }
    }

    @objc func screensChanged() {
        buildWindows()
    }

    @objc func togglePause(_ sender: NSMenuItem) {
        isPaused.toggle()
        sender.title = isPaused ? "Resume Aquarium" : "Pause Aquarium"
        for w in windows {
            if isPaused { w.orderOut(nil) } else { w.orderBack(nil) }
        }
    }

    @objc func reloadAll() {
        webViews.forEach { $0.reload() }
    }

    @objc func quitApp() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
