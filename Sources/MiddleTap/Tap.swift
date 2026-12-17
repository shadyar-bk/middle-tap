struct Finger: Sendable {
  let id: Int32
  let x, y: Float
}

struct Tap {
  private var start: Double?
  private var lastTime: Double?
  private var origins = [Int32: Finger]()
  private var previous = Set<Int32>()
  private var rejected = false
  private var lifting = false

  // Once rejected, wait for a clean release before considering another tap.
  mutating func cancel() {
    rejected = true
  }

  mutating func frame(_ fingers: [Finger], at time: Double, blocked: Bool = false) -> Bool {
    if blocked || !time.isFinite || time < (lastTime ?? time) { cancel() }
    lastTime = time
    if fingers.isEmpty {
      defer { self = Tap() }
      guard let start else { return false }
      return !rejected && origins.count == 3 && (0.03...0.22).contains(time - start)
    }

    if start == nil { start = time }
    guard !rejected, let start, time - start <= 0.22, fingers.count <= 3 else {
      cancel()
      return false
    }
    let ids = Set(fingers.map(\.id))
    if !previous.isSubset(of: ids) { lifting = true }
    // After the first lift, even a returning contact with the same ID cancels.
    guard ids.count == fingers.count, !lifting || ids.isSubset(of: previous) else {
      cancel()
      return false
    }
    previous = ids
    for finger in fingers {
      if origins[finger.id] == nil {
        guard time - start <= 0.10 else {
          cancel()
          return false
        }
        origins[finger.id] = finger
      }
      guard let origin = origins[finger.id],
        (0...1).contains(finger.x), (0...1).contains(finger.y),
        abs(finger.x - origin.x) < 0.014, abs(finger.y - origin.y) < 0.021
      else {
        cancel()
        return false
      }
    }
    return false
  }
}
