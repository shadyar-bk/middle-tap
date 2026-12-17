import DroppyKit
import SwiftUI

extension MiddleTapDroplet: SettingsPaneProviding {
    public func makeSettingsPane(context: SettingsPaneContext) -> AnyView {
        AnyView(MiddleTapSettings(droplet: self))
    }

    public var settingsSearchEntries: [SettingsSearchEntry] {
        [SettingsSearchEntry(title: "Three-finger middle-click", keywords: ["trackpad", "tap"])]
    }
}

private struct MiddleTapSettings: View {
    @ObservedObject var droplet: MiddleTapDroplet

    var body: some View {
        // Droppy supplies the page title, icon and permission controls.
        DropletSettingsPane {
            DropletSettingsCard {
                DropletToggleRow(
                    title: "Three-finger middle-click",
                    subtitle: droplet.detail,
                    isOn: Binding(get: { droplet.enabled }, set: { droplet.setEnabled($0) })
                )
            }
        }
    }
}
