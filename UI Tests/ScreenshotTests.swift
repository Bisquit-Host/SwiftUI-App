import XCTest
import OSLog

/// Captures every screen in `ScreenshotScreen` on the current simulator, in every iPhone Duo pose and requested appearance
///
/// Run through `scripts/screenshots.sh`, which builds, runs this on every device and generates the comparison page
/// Each screenshot is attached as `shot|<device>|<pose>|<appearance>|<order>|<screen>` so the script can sort them
@MainActor
final class ScreenshotTests: XCTestCase {
    private let logger = Logger(subsystem: "host.bisquit.Bisquit-host.UI-Tests", category: "Screenshots")

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testCaptureScreens() throws {
        let device = XCUIDevice.shared
        let deviceName = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "Unknown device"
        let poses = device.hinge == nil ? [ScreenshotPose.standard] : ScreenshotPose.duoPoses
        let appearances = Self.appearances(for: deviceName)
        let screens = Self.requestedScreens()

        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]

        logger.info("📸 \(deviceName): \(poses.count) poses, \(appearances.count) appearances, \(screens.count) screens")

        for appearance in appearances {
            device.appearance = appearance.deviceAppearance
            // The switch applies asynchronously, launching straight away can still capture the previous appearance
            pause(3)

            for pose in poses {
                app.terminate()

                if let angle = pose.angle {
                    device.hinge?.angle = angle
                    pause(2)
                }

                app.launch()
                try ensureSignedIn(app, deviceName: deviceName)

                for (index, screen) in screens.enumerated() {
                    try screen.open(app)
                    pause(screen.settleDelay)

                    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
                    attachment.name = ["shot", deviceName, pose.name, appearance.rawValue, String(index), screen.name].joined(separator: "|")
                    attachment.lifetime = .keepAlways
                    add(attachment)
                }
            }
        }

        if device.hinge != nil {
            device.hinge?.angle = .pi
        }

        device.appearance = .dark
    }

    // MARK: - Sign in check

    private func ensureSignedIn(_ app: XCUIApplication, deviceName: String) throws {
        let calagopusTab = ScreenshotScreen.calagopusTab(in: app)
        let passwordField = app.secureTextFields.firstMatch
        let deadline = Date.now.addingTimeInterval(30)

        while Date.now < deadline {
            if calagopusTab.exists {
                return
            }

            if passwordField.exists {
                throw ScreenshotError.notSignedIn(deviceName)
            }

            pause(0.5)
        }

        throw ScreenshotError.homeNotLoaded(deviceName)
    }

    // MARK: - Configuration

    /// Every device is captured in dark; devices listed in `SHOT_LIGHT_DEVICES` (comma separated) are also captured in light
    private static func appearances(for deviceName: String) -> [ScreenshotAppearance] {
        let lightDevices = (ProcessInfo.processInfo.environment["SHOT_LIGHT_DEVICES"] ?? "")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }

        return lightDevices.contains(deviceName) ? [.dark, .light] : [.dark]
    }

    /// `SHOT_SCREENS` (comma separated screen names) limits the run to those screens, in catalog order
    private static func requestedScreens() -> [ScreenshotScreen] {
        guard let filter = ProcessInfo.processInfo.environment["SHOT_SCREENS"], !filter.isEmpty else {
            return ScreenshotScreen.allCases
        }

        let names = Set(filter.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) })
        return ScreenshotScreen.allCases.filter { names.contains($0.name) }
    }
}

// MARK: - Screens

/// The screens to capture, in navigation order: each one starts from where the previous one left off
enum ScreenshotScreen: String, CaseIterable {
    case calagopusHome = "calagopus-home"
    case serverDashboard = "server-dashboard"

    var name: String { rawValue }

    var settleDelay: TimeInterval {
        switch self {
        case .calagopusHome: 3
        case .serverDashboard: 5
        }
    }

    @MainActor
    func open(_ app: XCUIApplication) throws {
        switch self {
        case .calagopusHome:
            let tab = Self.calagopusTab(in: app)
            tab.tap()

            guard app.buttons["serverCard"].firstMatch.waitForExistence(timeout: 30) else {
                throw ScreenshotError.elementMissing("server card", screen: name)
            }

        case .serverDashboard:
            let card = app.buttons["serverCard"].firstMatch

            guard card.waitForExistence(timeout: 30) else {
                throw ScreenshotError.elementMissing("server card", screen: name)
            }

            card.tap()
        }
    }

    @MainActor
    static func calagopusTab(in app: XCUIApplication) -> XCUIElement {
        let tabBarButton = app.tabBars.buttons["Calagopus"]
        return tabBarButton.exists ? tabBarButton : app.buttons["Calagopus"].firstMatch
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
            ScreenshotPose(name: "half-open", angle: .pi / 2),
            ScreenshotPose(name: "unfolded", angle: .pi)
        ]
    }
}

enum ScreenshotAppearance: String {
    case dark, light

    var deviceAppearance: XCUIDevice.Appearance {
        switch self {
        case .dark: .dark
        case .light: .light
        }
    }
}

enum ScreenshotError: LocalizedError {
    case notSignedIn(String)
    case homeNotLoaded(String)
    case elementMissing(String, screen: String)

    var errorDescription: String? {
        switch self {
        case .notSignedIn(let device):
            "SCREENSHOT_ERROR: Not signed in on \(device). Sign in to the Debug app (host.bisquit.Bisquit-host.debug) on this simulator and run again"
        case .homeNotLoaded(let device):
            "SCREENSHOT_ERROR: Home view didn't load on \(device) within 30 seconds"
        case .elementMissing(let element, let screen):
            "SCREENSHOT_ERROR: Couldn't find the \(element) while opening \(screen)"
        }
    }
}

@MainActor
private func pause(_ seconds: TimeInterval) {
    RunLoop.current.run(until: .now.addingTimeInterval(seconds))
}
