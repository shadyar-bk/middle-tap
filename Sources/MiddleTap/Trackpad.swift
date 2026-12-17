import AppKit

private typealias Device = UnsafeMutableRawPointer
private typealias Callback =
  @convention(c) (Device, UnsafeRawPointer?, Int32, Double, Int32) -> Int32
private typealias Register = @convention(c) (Device, Callback) -> Void
private typealias Single = @convention(c) (Device) -> Void

private func mousePressed() -> Bool {
  CGEventSource.buttonState(.combinedSessionState, button: .left)
    || CGEventSource.buttonState(.combinedSessionState, button: .right)
    || CGEventSource.buttonState(.combinedSessionState, button: .center)
}

// The contact buffer belongs to the driver and expires on return.
// Copy only active contact IDs and normalized positions. Never retain raw frames.
private let receive: Callback = { device, buffer, count, _, _ in
  let key = UInt(bitPattern: device)
  let now = ProcessInfo.processInfo.systemUptime
  var points = [Finger]()
  var invalid = count < 0 || count > 3 || (buffer == nil && count > 0)
  if let buffer, !invalid {
    for i in 0..<Int(count) {
      let p = buffer.advanced(by: i * 96)
      let state = p.loadUnaligned(fromByteOffset: 20, as: Int32.self)
      if !(0...7).contains(state) {
        invalid = true
        break
      }
      guard state == 3 || state == 4 else { continue }
      points.append(
        Finger(
          id: p.loadUnaligned(fromByteOffset: 16, as: Int32.self),
          x: p.loadUnaligned(fromByteOffset: 32, as: Float.self),
          y: p.loadUnaligned(fromByteOffset: 36, as: Float.self)))
    }
  }
  let pressed = mousePressed()
  DispatchQueue.main.async { [points, invalid] in
    Trackpad.active?.consume(key, points, now, invalid, pressed)
  }
  return 0
}

@MainActor final class Trackpad {
  fileprivate static weak var active: Trackpad?
  private var tap = Tap()
  private var device: Device?
  private var unregister: Register?
  private var stopDevice: Single?
  private var release: Single?
  private var earliest = 0.0
  private static let library = dlopen(
    "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport",
    RTLD_LOCAL | RTLD_NOW)

  func start() -> Bool {
    if device != nil { return true }
    guard Self.active == nil, let handle = Self.library else { return false }
    func get<T>(_ name: String, _: T.Type) -> T? {
      guard let symbol = dlsym(handle, name) else { return nil }
      return unsafeBitCast(symbol, to: T.self)
    }
    guard let create = get("MTDeviceCreateDefault", (@convention(c) () -> Device?).self),
      let register = get("MTRegisterContactFrameCallback", Register.self),
      let remove = get("MTUnregisterContactFrameCallback", Register.self),
      let begin = get("MTDeviceStart", (@convention(c) (Device, Int32) -> Void).self),
      let end = get("MTDeviceStop", Single.self),
      let dispose = get("MTDeviceRelease", Single.self),
      let running = get("MTDeviceIsRunning", (@convention(c) (Device) -> Bool).self),
      let d = create()
    else { return false }
    device = d
    unregister = remove
    stopDevice = end
    release = dispose
    earliest = ProcessInfo.processInfo.systemUptime
    Self.active = self
    register(d, receive)
    begin(d, 0)
    if !running(d) {
      stop()
      return false
    }
    return true
  }

  func stop() {
    guard let d = device else { return }
    Self.active = nil
    device = nil
    unregister?(d, receive)
    stopDevice?(d)
    release?(d)
    tap = Tap()
  }

  fileprivate func consume(
    _ key: UInt, _ points: [Finger], _ now: Double, _ invalid: Bool, _ pressed: Bool
  ) {
    guard let device, UInt(bitPattern: device) == key, now >= earliest else { return }
    if invalid {
      tap.cancel()
      return
    }
    let stale = ProcessInfo.processInfo.systemUptime - now >= 0.1
    guard tap.frame(points, at: now, blocked: pressed || stale),
      !mousePressed(),
      CGPreflightPostEventAccess(), let location = CGEvent(source: nil)?.location,
      let down = CGEvent(
        mouseEventSource: nil, mouseType: .otherMouseDown, mouseCursorPosition: location,
        mouseButton: .center),
      let up = CGEvent(
        mouseEventSource: nil, mouseType: .otherMouseUp, mouseCursorPosition: location,
        mouseButton: .center)
    else { return }
    down.post(tap: .cghidEventTap)
    up.post(tap: .cghidEventTap)
  }
}
