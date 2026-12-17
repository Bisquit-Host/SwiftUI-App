import XCTest
import OSLog

/// Captures every screen of the app on the current simulator, in every iPhone Duo pose
///
/// Read-only: it only opens screens, menus and sheets and closes them again, it never confirms or changes anything
/// Screens that change something just by opening them are left out: the VDS SSH tab (logs in), 2FA setup (creates a secret),
/// Agent chat (creates a chat), text file previews (join a live editing session) and adding a payment method
///
/// The script sets the simulator's appearance with `simctl ui` before each pass and passes it as `SHOT_APPEARANCE` to label the shots
/// Run through `scripts/screenshots.sh`, which builds, runs this on every device and generates the comparison page
/// Each screenshot is attached as `shot|<device>|<pose>|<appearance>|<order>|<screen>` so the script can sort them
@MainActor
final class ScreenshotTests: XCTestCase {
    private let logger = Logger(subsystem: "host.bisquit.Bisquit-host.UI-Tests", category: "Screenshots")

    override func setUp() async throws {
        // One screen failing to open shouldn't stop the rest
        continueAfterFailure = true
    }

    func testCaptureScreens() throws {
        let device = XCUIDevice.shared
        let deviceName = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "Unknown device"
        let poses = device.hinge == nil ? [ScreenshotPose.standard] : ScreenshotPose.duoPoses
        let appearance = ScreenshotAppearance(rawValue: ProcessInfo.processInfo.environment["SHOT_APPEARANCE"] ?? "") ?? .dark
        let requested = Self.requestedScreens()

        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]

        logger.info("📸 \(deviceName): \(poses.count) poses, \(appearance.rawValue)")

        for pose in poses {
            if let angle = pose.angle {
                app.terminate()
                device.hinge?.angle = angle
                pause(2)
            }

            // Screens are captured in portrait; a previous session may have left the simulator rotated
            device.orientation = .portrait
            pause(1)

            for group in ScreenshotCatalog.groups where requested == nil || !requested!.isDisjoint(with: group.screens) {
                let shooter = Shooter(app: app, test: self, deviceName: deviceName, pose: pose, appearance: appearance, requested: requested)

                app.terminate()
                app.launch()
                try shooter.ensureSignedIn()
                shooter.dismissUpdateSheet()

                do {
                    try group.run(shooter)
                } catch {
                    shooter.report("\(group.name) stopped: \(error.localizedDescription)")
                }
            }
        }

        if device.hinge != nil {
            device.hinge?.angle = .pi
        }
    }

    /// `SHOT_SCREENS` (comma separated screen ids) limits the run to those screens
    private static func requestedScreens() -> Set<String>? {
        guard let filter = ProcessInfo.processInfo.environment["SHOT_SCREENS"], !filter.isEmpty else {
            return nil
        }

        return Set(filter.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) })
    }
}

// MARK: - Catalog

/// A run of screens that starts from a freshly launched app on the home view
struct ScreenshotGroup {
    let name: String
    let screens: Set<String>
    let run: @MainActor (Shooter) throws -> Void
}

@MainActor
enum ScreenshotCatalog {
    /// Page order of every screen
    static let order = [
        "calagopus-home",
        "panel-dashboard", "panel-console", "panel-settings", "panel-logs",
        "panel-files", "files-folder",
        "panel-backups", "backup-details",
        "panel-databases", "panel-allocations",
        "panel-versions", "panel-plugins", "panel-mods", "panel-modpacks",
        "panel-schedules", "panel-users", "panel-startup", "panel-subdomains",
        "billing-dashboard", "billing-topup",
        "billing-plans-cloud", "billing-order", "billing-plans-game", "billing-plans-bot",
        "support-tickets", "ticket-details", "wiki",
        "vds-general", "vds-reinstall-os", "vds-protection", "vds-attacks", "vds-history",
        "service-details",
        "settings-account", "settings-passkeys", "settings-app", "settings-debug",
        "settings-calagopus", "settings-api-keys", "settings-ssh-keys",
    ]

    /// Sidebar rows of the server panel and the screen id each one is captured as
    static let panelTabs: [(title: String, screen: String, settle: TimeInterval)] = [
        ("Dashboard", "panel-dashboard", 4),
        ("Console", "panel-console", 4),
        ("Settings", "panel-settings", 3),
        ("Logs", "panel-logs", 4),
        ("Files", "panel-files", 3),
        ("Backups", "panel-backups", 3),
        ("Databases", "panel-databases", 3),
        ("Allocations", "panel-allocations", 3),
        ("Versions", "panel-versions", 4),
        ("Plugins", "panel-plugins", 5),
        ("Mods", "panel-mods", 5),
        ("Modpacks", "panel-modpacks", 5),
        ("Schedules", "panel-schedules", 3),
        ("Users", "panel-users", 3),
        ("Startup", "panel-startup", 3),
        ("Subdomains", "panel-subdomains", 3),
    ]

    static let groups: [ScreenshotGroup] = [panel, billing, services, settings]

    // MARK: Calagopus panel

    static let panel = ScreenshotGroup(
        name: "Calagopus panel",
        screens: Set(["calagopus-home", "files-folder", "backup-details"] + panelTabs.map(\.screen))
    ) { shot in
        try shot.selectTab("Calagopus")
        try shot.waitFor(identifier: "serverCard")
        shot.capture("calagopus-home", settle: 3)

        try shot.tap(identifier: "serverCard")
        pause(3)

        for tab in panelTabs {
            shot.attempt(tab.screen) {
                try shot.openPanelTab(tab.title)
                shot.capture(tab.screen, settle: tab.settle)

                if tab.screen == "panel-files", shot.wants("files-folder") {
                    try shot.tap(identifier: "folderRow", timeout: 8)
                    shot.capture("files-folder", settle: 3)
                    try shot.back()
                }

                if tab.screen == "panel-backups", shot.wants("backup-details") {
                    try shot.tap(identifier: "backupCard", timeout: 8)
                    shot.capture("backup-details", settle: 3)
                    try shot.tap("Close")
                }
            }
        }
    }

    // MARK: Billing

    static let billing = ScreenshotGroup(
        name: "Billing",
        screens: ["billing-dashboard", "billing-topup", "billing-plans-cloud", "billing-order", "billing-plans-game",
                  "billing-plans-bot", "support-tickets", "ticket-details", "wiki"]
    ) { shot in
        try shot.selectTab("Billing")
        try shot.waitFor(containing: "My services")
        shot.capture("billing-dashboard", settle: 3)

        shot.attempt("billing-topup") {
            try shot.tapBalance()
            shot.capture("billing-topup", settle: 3)
            try shot.tap("Close")
        }

        shot.attempt("billing-plans-cloud") {
            try shot.tap(containing: "Cloud (VDS)")
            shot.capture("billing-plans-cloud", settle: 3)

            if shot.wants("billing-order") {
                // Only opens the order sheet; buying needs "Confirm purchase" and a confirmation
                try shot.tap("Buy")
                shot.capture("billing-order", settle: 4)
                shot.swipeSheetDown()
            }
            
            try shot.back()
        }

        shot.attempt("billing-plans-game") {
            try shot.tap(containing: "Game hosting")
            shot.capture("billing-plans-game", settle: 3)
            try shot.back()
        }

        shot.attempt("billing-plans-bot") {
            try shot.tap(containing: "Bot hosting")
            shot.capture("billing-plans-bot", settle: 3)
            try shot.back()
        }

        shot.attempt("support-tickets") {
            try shot.tap(containing: "Support")
            shot.capture("support-tickets", settle: 3)

            if shot.wants("ticket-details"), shot.exists(identifier: "ticketCard", timeout: 5) {
                try shot.tap(identifier: "ticketCard")
                shot.capture("ticket-details", settle: 4)
                try shot.back()
            }

            try shot.back()
        }

        shot.attempt("wiki") {
            try shot.tap(containing: "Wiki")
            shot.capture("wiki", settle: 5)
            try shot.back()
        }
    }

    // MARK: Services

    static let services = ScreenshotGroup(
        name: "Services",
        screens: ["vds-general", "vds-reinstall-os", "vds-protection", "vds-attacks", "vds-history", "service-details"]
    ) { shot in
        try shot.selectTab("Billing")
        try shot.waitFor(identifier: "serviceCard")

        var capturedVDS = false
        var capturedService = false
        let count = min(shot.app.buttons.matching(identifier: "serviceCard").count, 5)

        for index in 0..<count where !(capturedVDS && capturedService) {
            shot.app.buttons.matching(identifier: "serviceCard").element(boundBy: index).tap()
            pause(3)

            // Cloud servers have their own tab bar with a Protection tab
            let isVDS = shot.exists("Protection", timeout: 2)

            if isVDS, !capturedVDS {
                capturedVDS = true
                shot.captureVDS()
            } else if !isVDS, !capturedService {
                capturedService = true
                shot.capture("service-details", settle: 2)
            }

            try shot.back()
            pause(1)
        }
    }

    // MARK: Settings

    static let settings = ScreenshotGroup(
        name: "Settings",
        screens: ["settings-account", "settings-passkeys", "settings-app", "settings-debug",
                  "settings-calagopus", "settings-api-keys", "settings-ssh-keys"]
    ) { shot in
        try shot.selectTab("Billing")
        try shot.tap("Settings")
        pause(2)

        shot.attempt("settings-account") {
            try shot.selectTab("Account")
            shot.capture("settings-account", settle: 3)

            if shot.wants("settings-passkeys") {
                try shot.tap(containing: "Passkeys")
                shot.capture("settings-passkeys", settle: 3)
                try shot.back()
            }
        }

        shot.attempt("settings-app") {
            try shot.selectTab("App")
            shot.capture("settings-app", settle: 2)

            if shot.wants("settings-debug") {
                try shot.tap("Debug")
                shot.capture("settings-debug", settle: 2)
                try shot.back()
            }
        }

        shot.attempt("settings-calagopus") {
            try shot.selectTab("Calagopus")
            shot.capture("settings-calagopus", settle: 2)

            if shot.wants("settings-api-keys") {
                try shot.tap("API keys")
                shot.capture("settings-api-keys", settle: 3)
                try shot.back()
            }

            if shot.wants("settings-ssh-keys") {
                try shot.tap("SSH-keys")
                shot.capture("settings-ssh-keys", settle: 3)
                try shot.back()
            }
        }

        shot.swipeSheetDown()
    }
}

// MARK: - Shooter

/// Navigates the app and captures screenshots, refusing to tap anything that could change data
@MainActor
final class Shooter {
    let app: XCUIApplication
    private let test: XCTestCase
    private let deviceName: String
    private let pose: ScreenshotPose
    private let appearance: ScreenshotAppearance
    private let requested: Set<String>?

    /// Labels that run or confirm an action somewhere in the app, never tapped
    private static let forbidden: Set<String> = [
        "Start", "Stop", "Restart", "Kill", "Power", "Reinstall", "Install", "Update", "Delete", "Log out",
        "Confirm", "Confirm purchase", "Confirm payment", "Top up", "Send", "Execute", "Restore", "Create",
        "Save", "Change plan", "Renew for", "Rotate password", "Regenerate password", "Sync", "Redeem",
    ]

    init(app: XCUIApplication, test: XCTestCase, deviceName: String, pose: ScreenshotPose, appearance: ScreenshotAppearance, requested: Set<String>?) {
        self.app = app
        self.test = test
        self.deviceName = deviceName
        self.pose = pose
        self.appearance = appearance
        self.requested = requested
    }

    func wants(_ screen: String) -> Bool {
        requested?.contains(screen) ?? true
    }

    // MARK: Capture

    func capture(_ screen: String, settle: TimeInterval) {
        guard wants(screen) else {
            return
        }

        pause(settle)

        let order = ScreenshotCatalog.order.firstIndex(of: screen) ?? ScreenshotCatalog.order.count
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = ["shot", deviceName, pose.name, appearance.rawValue, String(order), screen].joined(separator: "|")
        attachment.lifetime = .keepAlways
        test.add(attachment)
    }

    /// Runs one screen's steps; a failure is reported and the group carries on with the next screen
    func attempt(_ screen: String, _ steps: () throws -> Void) {
        guard wants(screen) else {
            return
        }

        do {
            try steps()
        } catch {
            report("\(screen): \(error.localizedDescription)")
        }
    }

    func report(_ message: String) {
        let posePart = pose.angle == nil ? "" : " (\(pose.name))"
        test.record(XCTIssue(type: .assertionFailure, compactDescription: "SCREENSHOT_ERROR: \(deviceName)\(posePart): \(message)"))
    }

    // MARK: VDS

    func captureVDS() {
        capture("vds-general", settle: 3)

        attempt("vds-reinstall-os") {
            // Only opens the OS list; reinstalling needs "Reinstall" and a confirmation, the sheet is closed with "Close"
            try tap("More")
            try tap("Reinstall OS")
            capture("vds-reinstall-os", settle: 3)
            try tap("Close")
        }

        attempt("vds-protection") {
            try selectTab("Protection")
            capture("vds-protection", settle: 3)

            if wants("vds-attacks"), exists("View all", timeout: 2) {
                try tap("View all")
                capture("vds-attacks", settle: 3)
                try back()
            }
        }

        attempt("vds-history") {
            try selectTab("History")
            capture("vds-history", settle: 3)
        }

        try? selectTab("General")
    }

    // MARK: Navigation

    func ensureSignedIn() throws {
        let passwordField = app.secureTextFields.firstMatch
        let deadline = Date.now.addingTimeInterval(30)

        while Date.now < deadline {
            if app.tabBars.buttons["Calagopus"].exists || app.buttons["Calagopus"].exists {
                return
            }

            if passwordField.exists {
                throw ScreenshotError.notSignedIn(deviceName)
            }

            pause(0.5)
        }

        throw ScreenshotError.homeNotLoaded(deviceName)
    }

    /// The App Store update cover can appear shortly after launch
    func dismissUpdateSheet() {
        let later = app.buttons["Update later"]

        if later.waitForExistence(timeout: 2) {
            later.tap()
            pause(1)
        }
    }

    func tap(_ label: String, timeout: TimeInterval = 10) throws {
        try guardSafe(label)

        let predicate = NSPredicate(format: "label == %@", label)

        let queries = [
            app.buttons.matching(predicate),
            app.popUpButtons.matching(predicate),
            app.menuItems.matching(predicate),
            app.cells.matching(predicate),
        ]

        guard let element = hittable(queries, timeout: timeout) ?? scrolledToHittable(queries, matching: predicate) else {
            throw ScreenshotError.elementMissing("\"\(label)\"")
        }

        element.tap()
        pause(1)
    }

    func tap(containing text: String, timeout: TimeInterval = 10) throws {
        let predicate = NSPredicate(format: "label CONTAINS %@", text)
        let queries = [app.buttons.matching(predicate), app.cells.matching(predicate), app.staticTexts.matching(predicate)]

        guard let element = hittable(queries, timeout: timeout) ?? scrolledToHittable(queries, matching: predicate) else {
            throw ScreenshotError.elementMissing("button containing \"\(text)\"")
        }

        try guardSafe(element.label)
        element.tap()
        pause(1)
    }

    func tap(identifier: String, timeout: TimeInterval = 10) throws {
        guard let element = hittable([app.buttons.matching(identifier: identifier), app.cells.matching(identifier: identifier)], timeout: timeout) else {
            throw ScreenshotError.elementMissing("\"\(identifier)\"")
        }

        element.tap()
        pause(1)
    }

    /// Selects a tab by label; when several tab bars show it (a sheet over the home view), the front one is used
    func selectTab(_ label: String) throws {
        let deadline = Date.now.addingTimeInterval(10)

        repeat {
            let candidates = app.buttons.matching(NSPredicate(format: "label == %@", label)).allElementsBoundByIndex
                .filter { $0.exists && $0.isHittable && $0.frame.height < 120 }

            if let tab = candidates.max(by: { $0.frame.minY < $1.frame.minY }) {
                tab.tap()
                pause(1)
                return
            }

            pause(0.4)
        } while Date.now < deadline

        throw ScreenshotError.elementMissing("tab \"\(label)\"")
    }

    /// Taps the toolbar button that shows the balance, whatever the currency
    func tapBalance() throws {
        let buttons = app.navigationBars.buttons.allElementsBoundByIndex

        guard let balance = buttons.first(where: { $0.isHittable && !["Settings", "Agent", "Back"].contains($0.label) && !$0.label.isEmpty }) else {
            throw ScreenshotError.elementMissing("balance button")
        }

        // Shows "Top up" when the balance is negative, which only opens the sheet
        balance.tap()
        pause(1)
    }

    /// Taps the back button; pushed screens inside sheets label it with the previous title, so the leftmost one is used then
    func back() throws {
        // The Duo puts the back button in a side toolbar, not the navigation bar
        let backQueries = [
            app.navigationBars.buttons.matching(NSPredicate(format: "label == %@", "Back")),
            app.buttons.matching(identifier: "BackButton"),
            app.toolbars.buttons.matching(NSPredicate(format: "label == %@", "Back")),
        ]

        if let button = hittable(backQueries, timeout: 3) {
            button.tap()
            pause(1)
            return
        }

        let leading = app.navigationBars.buttons.allElementsBoundByIndex
            .filter { $0.exists && $0.isHittable && !Self.forbidden.contains($0.label) && $0.label != "Close" }
            .min { $0.frame.minX < $1.frame.minX }

        guard let leading else {
            throw ScreenshotError.elementMissing("back button")
        }

        leading.tap()
        pause(1)
    }

    /// Opens a server panel tab, through the drawer on compact width
    func openPanelTab(_ title: String) throws {
        let openSidebar = app.buttons["Open sidebar"]

        if openSidebar.exists, openSidebar.isHittable {
            openSidebar.tap()
            pause(0.8)
        }

        let predicate = NSPredicate(format: "label == %@", title)
        var row = hittable([app.buttons.matching(predicate)], timeout: 3)

        // Lower rows need the sidebar scrolled
        if row == nil {
            // Drag from the lowest visible row to the highest, so the sidebar scrolls rather than the page next to it.
            // Both ends are element coordinates, which stay right on the Duo's rotated interface
            let rows = app.buttons.matching(NSPredicate(format: "label IN %@", ScreenshotCatalog.panelTabs.map(\.title)))

            for _ in 0..<6 where row == nil {
                let visible = rows.allElementsBoundByIndex
                    .filter { $0.exists && $0.isHittable && !$0.frame.isEmpty }
                    .sorted { $0.frame.minY < $1.frame.minY }

                guard let top = visible.first, let bottom = visible.last, top != bottom else {
                    break
                }

                // The smallest scroll view around the rows is the sidebar
                let sidebar = app.scrollViews.allElementsBoundByIndex
                    .filter { $0.exists && $0.frame.contains(top.frame) && $0.frame.contains(bottom.frame) }
                    .min { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }

                if let sidebar {
                    sidebar.swipeUp(velocity: .default)
                } else {
                    let center = CGVector(dx: 0.5, dy: 0.5)
                    bottom.coordinate(withNormalizedOffset: center)
                        .press(forDuration: 0.05, thenDragTo: top.coordinate(withNormalizedOffset: center), withVelocity: .fast, thenHoldForDuration: 0.1)
                }

                pause(0.8)
                row = hittable([app.buttons.matching(predicate)], timeout: 1)
            }
        }

        // On the folded Duo the drawer ignores test gestures, but tapping a row lets XCTest scroll it into view itself
        let target = row ?? app.buttons.matching(predicate).firstMatch

        guard target.exists else {
            throw ScreenshotError.elementMissing("sidebar row \"\(title)\"")
        }

        // Selecting a row also closes the drawer
        target.tap()
        pause(1)
    }

    /// Closes a sheet that has no close button
    func swipeSheetDown() {
        // Start on the sheet's navigation bar (the frontmost one), so the drag grabs the sheet wherever it sits
        if let bar = app.navigationBars.allElementsBoundByIndex.last(where: { $0.exists && $0.isHittable }) {
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98))
            bar.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 0.05, thenDragTo: end)
            pause(1.2)
            return
        }

        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98))
        start.press(forDuration: 0.05, thenDragTo: end)
        pause(1.2)
    }

    func waitFor(identifier: String, timeout: TimeInterval = 30) throws {
        guard app.buttons.matching(identifier: identifier).firstMatch.waitForExistence(timeout: timeout) else {
            throw ScreenshotError.elementMissing("\"\(identifier)\"")
        }
    }

    func waitFor(containing text: String, timeout: TimeInterval = 30) throws {
        let element = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch

        guard element.waitForExistence(timeout: timeout) else {
            throw ScreenshotError.elementMissing("\"\(text)\"")
        }
    }

    func exists(_ label: String, timeout: TimeInterval) -> Bool {
        app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch.waitForExistence(timeout: timeout)
    }

    func exists(identifier: String, timeout: TimeInterval) -> Bool {
        app.buttons.matching(identifier: identifier).firstMatch.waitForExistence(timeout: timeout)
    }

    // MARK: Helpers

    private func guardSafe(_ label: String) throws {
        let words = label.components(separatedBy: CharacterSet(charactersIn: ",")).map { $0.trimmingCharacters(in: .whitespaces) }

        if Self.forbidden.contains(label) || words.contains(where: Self.forbidden.contains) {
            throw ScreenshotError.forbidden(label)
        }
    }

    /// Scrolls the front scroll view down step by step until an element that exists off screen becomes tappable
    /// Scrolls the list holding the element until it's hittable
    private func scrolledToHittable(_ queries: [XCUIElementQuery], matching predicate: NSPredicate) -> XCUIElement? {
        for _ in 0..<5 {
            guard let holder = scrollView(containing: predicate) else {
                return nil
            }

            holder.swipeUp(velocity: .slow)
            pause(0.8)

            if let element = hittable(queries, timeout: 0.5) {
                return element
            }
        }

        return nil
    }

    /// The innermost visible scroll view holding a match, or the frontmost one when lazy rows don't exist yet.
    /// Element gestures stay inside sheets on iPad and follow the Duo's rotated interface, unlike app coordinates
    private func scrollView(containing predicate: NSPredicate) -> XCUIElement? {
        let visible: (XCUIElement) -> Bool = { $0.exists && $0.isHittable }

        return app.scrollViews.containing(predicate).allElementsBoundByIndex.last(where: visible)
            ?? app.scrollViews.allElementsBoundByIndex.last(where: visible)
    }

    private func hittable(_ queries: [XCUIElementQuery], timeout: TimeInterval) -> XCUIElement? {
        let deadline = Date.now.addingTimeInterval(timeout)

        repeat {
            for query in queries {
                for element in query.allElementsBoundByIndex.prefix(12) where element.exists && element.isHittable {
                    return element
                }
            }

            pause(0.3)
        } while Date.now < deadline

        return nil
    }
}

// MARK: - Poses & appearances

struct ScreenshotPose {
    let name: String
    let angle: CGFloat?

    static let standard = ScreenshotPose(name: "default", angle: nil)

    /// `SHOT_DUO_POSES` overrides these as `name:angle` pairs, e.g. `folded:0,open:3.1416`
    static var duoPoses: [ScreenshotPose] {
        if let override = ProcessInfo.processInfo.environment["SHOT_DUO_POSES"], !override.isEmpty {
            return override.split(separator: ",").compactMap {
                let parts = $0.split(separator: ":")

                guard parts.count == 2, let angle = Double(parts[1]) else {
                    return nil
                }

                return ScreenshotPose(name: String(parts[0]), angle: angle)
            }
        }

        return [
            ScreenshotPose(name: "folded", angle: 0),
            ScreenshotPose(name: "unfolded", angle: .pi)
        ]
    }
}

enum ScreenshotAppearance: String {
    case dark, light
}

enum ScreenshotError: LocalizedError {
    case notSignedIn(String)
    case homeNotLoaded(String)
    case elementMissing(String)
    case forbidden(String)

    var errorDescription: String? {
        switch self {
        case .notSignedIn(let device):
            "SCREENSHOT_ERROR: Not signed in on \(device). Sign in to the Debug app (host.bisquit.Bisquit-host.debug) on this simulator and run again"
        case .homeNotLoaded(let device):
            "SCREENSHOT_ERROR: Home view didn't load on \(device) within 30 seconds"
        case .elementMissing(let element):
            "couldn't find \(element)"
        case .forbidden(let label):
            "refused to tap \"\(label)\" because it could change data"
        }
    }
}

@MainActor
func pause(_ seconds: TimeInterval) {
    RunLoop.current.run(until: .now.addingTimeInterval(seconds))
}
