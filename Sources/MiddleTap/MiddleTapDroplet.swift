//
//  MiddleTapDroplet.swift
//  MiddleTap
//

import Combine
import DroppyKit
import SwiftUI

/// The class Droppy's loader instantiates, named in the bundle's
/// `NSPrincipalClass`. Keep it empty: it runs before the host is ready.
@objc(MiddleTapPrincipal)
public final class MiddleTapPrincipal: NSObject, DropletPrincipal {
    public override init() { super.init() }

    @MainActor public func makeDroplet() -> AnyObject { MiddleTapDroplet() }
}

/// MiddleTap.
@MainActor
public final class MiddleTapDroplet: NSObject, ObservableObject, Droplet {
    /// Must equal `DroppyDropletID` in the bundle's Info.plist and `id` in
    /// droplet.json. The loader refuses the bundle if the three disagree.
    public nonisolated static let id: DropletID = "middle-tap"

    private var host: DropletHost?

    private let trackpad = Trackpad()
    @Published private(set) var enabled = false
    @Published private(set) var detail = "Tap with three fingers and release without sliding. Dragging stays native."

    public func activate(host: DropletHost) throws {
        self.host = host
        if host.preferences.value(forKey: "enabled", default: false) { setEnabled(true) }
    }

    func setEnabled(_ value: Bool) {
        guard let host else { return }
        if !value {
            trackpad.stop()
            enabled = false
            detail = "Three-finger taps are off."
        } else if host.permissions.status(for: .accessibility) != .granted || !CGPreflightPostEventAccess() {
            trackpad.stop()
            enabled = false
            detail = "Allow Accessibility for Droppy in Permissions, then try again."
        } else if trackpad.start() {
            enabled = true
            detail = "Tap a link with three fingers to open it in a new tab."
        } else {
            detail = "Could not start the trackpad. Check the device and try again."
        }
        host.preferences.setValue(enabled, forKey: "enabled")
    }

    public func deactivate() {
        trackpad.stop()
        enabled = false
        host = nil
    }
}
