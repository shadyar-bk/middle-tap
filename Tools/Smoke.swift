import DroppyKit
import Foundation

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let data = try Data(contentsOf: url.appendingPathComponent("Contents/Resources/droplet.json"))
let manifest = try JSONDecoder().decode(DropletManifest.self, from: data)
try manifest.validate()
guard let bundle = Bundle(url: url) else { fatalError("Invalid bundle") }
try bundle.loadAndReturnError()
guard let cls = bundle.principalClass as? NSObject.Type,
  let principal = cls.init() as? DropletPrincipal,
  let instance = principal.makeDroplet() as? any Droplet & SettingsPaneProviding
else {
  fatalError("Missing principal, droplet or settings pane")
}
precondition(instance.id == manifest.id && manifest.id == "middle-tap")
precondition(bundle.object(forInfoDictionaryKey: "DroppyDropletID") as? String == "middle-tap")
print("Loaded MiddleTap with DroppyKit", DroppyKitBuild.apiVersion)
