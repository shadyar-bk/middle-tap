import Foundation

let three = (0..<3).map { Finger(id: Int32($0), x: Float($0 + 1) * 0.2, y: 0.5) }
let two = Array(three.prefix(2))
func check(_ frames: [[Finger]], _ expected: Bool, duration: Double = 0.13, blocked: Bool = false) {
  var tap = Tap()
  for (i, frame) in frames.enumerated() {
    precondition(!tap.frame(frame, at: Double(i) * 0.02, blocked: blocked))
  }
  precondition(tap.frame([], at: duration) == expected)
  precondition(!tap.frame([], at: duration + 0.01))
}
check([two, three, two], true)
check([three], true)
check([two], false)
check([three], false, duration: 0.4)
check([three], false, blocked: true)
check([three, three + [Finger(id: 4, x: 0.9, y: 0.3)], three], false)
check([three, three.map { Finger(id: $0.id, x: $0.x + 0.04, y: $0.y) }, three], false)
check([three, two, two + [Finger(id: 5, x: 0.6, y: 0.5)]], false)
check([three, two, three], false)
check([three, two, [three[1], three[2]]], false)
check([two, [three[1], three[2]], three], false)
check([three, Array(three.reversed()), two, [three[0]]], true)
check([[three[0], three[0], three[2]], three], false)
check([two + [Finger(id: 2, x: .nan, y: 0.5)]], false)
check([two + [Finger(id: 2, x: 0.5, y: 1.01)]], false)
check([three, two + [Finger(id: 2, x: three[2].x, y: 0.53)]], false)
check([three], false, duration: 0.029)
check([three], true, duration: 0.03)
check([three], true, duration: 0.22)
check([three], false, duration: 0.221)

var tap = Tap()
for arrival in [0.1, 0.101] {
  precondition(!tap.frame(two, at: 0))
  precondition(!tap.frame(three, at: arrival))
  precondition(tap.frame([], at: 0.15) == (arrival == 0.1))
}
precondition(!tap.frame(three, at: 0))
precondition(!tap.frame([], at: 0.1, blocked: true))
precondition(!tap.frame(three, at: 0))
precondition(!tap.frame(two, at: 0.08))
precondition(!tap.frame([], at: 0.05))
tap.cancel()
precondition(!tap.frame(three, at: 0))
precondition(!tap.frame([], at: 0.1))
precondition(!tap.frame(three, at: 0))
precondition(tap.frame([], at: 0.1))
print("Gesture tests passed")
