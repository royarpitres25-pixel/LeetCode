import CoreGraphics
import Foundation

extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
    static func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
    static func * (a: CGPoint, k: Double) -> CGPoint { CGPoint(x: a.x * k, y: a.y * k) }
}

private func mix(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }

private func unwrap(_ value: Double, near ref: Double) -> Double {
    var v = value
    while v - ref > 180 { v -= 360 }
    while v - ref < -180 { v += 360 }
    return v
}

/// A two-bone limb. Angles are absolute, in degrees: 0 points down, 90 points forward (+x), 180 points up.
/// When `target` is set the limb is solved with inverse kinematics to reach that point instead.
struct Limb {
    var upper: Double
    var lower: Double
    var target: CGPoint?
    var flip = false

    init(_ upper: Double, _ lower: Double) {
        self.upper = upper
        self.lower = lower
    }

    static func to(_ x: Double, _ y: Double, flip: Bool = false) -> Limb {
        var limb = Limb(0, 0)
        limb.target = CGPoint(x: x, y: y)
        limb.flip = flip
        return limb
    }

    /// `follow` drives the lower bone so it trails the upper one slightly (follow-through).
    static func lerp(_ a: Limb, _ b: Limb, _ t: Double, follow: Double? = nil) -> Limb {
        if let ta = a.target, let tb = b.target {
            return .to(mix(ta.x, tb.x, t), mix(ta.y, tb.y, t), flip: a.flip)
        }
        let bu = unwrap(b.upper, near: a.upper)
        let bl = unwrap(b.lower, near: a.lower)
        return Limb(mix(a.upper, bu, t), mix(a.lower, bl, follow ?? t))
    }
}

/// A body pose in a ~100×100 side-view space (y grows downward). Hip is the root.
struct Pose {
    var hip: CGPoint
    var torso: Double
    var head: Double
    var bend: Double
    var arm: Limb
    var farArm: Limb
    var leg: Limb
    var farLeg: Limb

    init(_ x: Double, _ y: Double, torso: Double = 180, head: Double = 0, bend: Double = 0,
         arm: Limb, farArm: Limb? = nil, leg: Limb, farLeg: Limb? = nil) {
        hip = CGPoint(x: x, y: y)
        self.torso = torso
        self.head = head
        self.bend = bend
        self.arm = arm
        self.farArm = farArm ?? arm
        self.leg = leg
        self.farLeg = farLeg ?? leg
    }

    static func lerp(_ a: Pose, _ b: Pose, _ t: Double, follow: Double? = nil) -> Pose {
        var p = a
        let f = follow ?? t
        p.hip = CGPoint(x: mix(a.hip.x, b.hip.x, t), y: mix(a.hip.y, b.hip.y, t))
        p.torso = mix(a.torso, b.torso, t)
        p.head = mix(a.head, b.head, f)
        p.bend = mix(a.bend, b.bend, t)
        p.arm = .lerp(a.arm, b.arm, t, follow: f)
        p.farArm = .lerp(a.farArm, b.farArm, t, follow: f)
        p.leg = .lerp(a.leg, b.leg, t, follow: f)
        p.farLeg = .lerp(a.farLeg, b.farLeg, t, follow: f)
        return p
    }

    /// Fills in the solved angles of IK limbs so poses can be blended in angle space.
    func resolved(front: Bool) -> Pose {
        let s = Rig.solve(self, front: front, female: false)
        var p = self
        p.arm.upper = s.angles[0]; p.arm.lower = s.angles[1]
        p.farArm.upper = s.angles[2]; p.farArm.lower = s.angles[3]
        p.leg.upper = s.angles[4]; p.leg.lower = s.angles[5]
        p.farLeg.upper = s.angles[6]; p.farLeg.lower = s.angles[7]
        return p
    }
}

struct Skeleton {
    var hip: CGPoint
    var hipNear: CGPoint
    var hipFar: CGPoint
    var shoulderNear: CGPoint
    var shoulderFar: CGPoint
    var neck: CGPoint
    var head: CGPoint
    var elbow: CGPoint
    var hand: CGPoint
    var farElbow: CGPoint
    var farHand: CGPoint
    var knee: CGPoint
    var foot: CGPoint
    var farKnee: CGPoint
    var farFoot: CGPoint
    var torsoDir: CGPoint
    var headDir: CGPoint
    var backNormal: CGPoint
    var bend: Double
    var angles: [Double]

    var points: [CGPoint] {
        [hip, hipNear, hipFar, shoulderNear, shoulderFar, neck, elbow, hand, farElbow, farHand, knee, foot, farKnee, farFoot]
    }
}

enum Rig {
    static let torsoLength = 27.0
    static let neckLength = 30.0
    static let headRadius = 6.5
    static let upperArm = 15.0
    static let forearm = 14.0
    static let thigh = 19.0
    static let shin = 19.0

    static func dir(_ degrees: Double) -> CGPoint {
        let r = degrees * .pi / 180
        return CGPoint(x: sin(r), y: cos(r))
    }

    static func angle(_ v: CGPoint) -> Double { atan2(Double(v.x), Double(v.y)) * 180 / .pi }

    static func ik(root: CGPoint, target: CGPoint, l1: Double, l2: Double, sign: Double) -> (Double, Double) {
        let v = target - root
        let dist = min(max(hypot(Double(v.x), Double(v.y)), abs(l1 - l2) + 0.01), l1 + l2 - 0.01)
        let base = angle(v)
        let c = (l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)
        let a = acos(min(1, max(-1, c))) * 180 / .pi
        let upper = base + sign * a
        let mid = root + dir(upper) * l1
        return (upper, angle(target - mid))
    }

    private static func chain(_ root: CGPoint, _ limb: Limb, _ l1: Double, _ l2: Double, _ sign: Double)
        -> (mid: CGPoint, end: CGPoint, upper: Double, lower: Double) {
        var upper = limb.upper
        var lower = limb.lower
        if let t = limb.target {
            (upper, lower) = ik(root: root, target: t, l1: l1, l2: l2, sign: limb.flip ? -sign : sign)
        }
        let mid = root + dir(upper) * l1
        return (mid, mid + dir(lower) * l2, upper, lower)
    }

    static func solve(_ p: Pose, front: Bool, female: Bool) -> Skeleton {
        let d = dir(p.torso)
        let n = CGPoint(x: d.y, y: -d.x)
        let shoulderCenter = p.hip + d * torsoLength
        let neck = p.hip + d * neckLength
        let hd = dir(p.torso + p.head)
        let head = neck + hd * (headRadius + 0.8)

        let shoulderHalf = front ? (female ? 6.2 : 7.5) : 0
        let hipHalf = front ? (female ? 5.0 : 4.3) : 0
        let sNear = shoulderCenter - n * shoulderHalf
        let sFar = shoulderCenter + n * shoulderHalf
        let hNear = p.hip - n * hipHalf
        let hFar = p.hip + n * hipHalf
        let mirror = front ? -1.0 : 1.0

        let arm = chain(sNear, p.arm, upperArm, forearm, -1)
        let farArm = chain(sFar, p.farArm, upperArm, forearm, -1 * mirror)
        let leg = chain(hNear, p.leg, thigh, shin, 1)
        let farLeg = chain(hFar, p.farLeg, thigh, shin, 1 * mirror)

        return Skeleton(
            hip: p.hip, hipNear: hNear, hipFar: hFar,
            shoulderNear: sNear, shoulderFar: sFar, neck: neck, head: head,
            elbow: arm.mid, hand: arm.end, farElbow: farArm.mid, farHand: farArm.end,
            knee: leg.mid, foot: leg.end, farKnee: farLeg.mid, farFoot: farLeg.end,
            torsoDir: d, headDir: hd, backNormal: n, bend: p.bend,
            angles: [arm.upper, arm.lower, farArm.upper, farArm.lower, leg.upper, leg.lower, farLeg.upper, farLeg.lower]
        )
    }
}

enum Prop {
    case ground(Double)
    case bar(CGPoint, ground: Double?)
    case box(CGRect)
    case parallelBars(y: Double, from: Double, to: Double, ground: Double)
    case wall(x: Double, ground: Double)
    case parallettes(x: Double, y: Double, ground: Double)
}

struct Key {
    let pose: Pose
    let hold: Double
    let move: Double
}

struct FigureAnimation {
    let keys: [Key]
    let front: Bool
    /// Constant-speed motion (circles) instead of eased start/stop between keys.
    let continuous: Bool
    let props: [Prop]
    /// Duration of one loop, which is also one rep for rep-based exercises.
    let cycle: Double
    let bounds: CGRect

    init(front: Bool = false, continuous: Bool = false, props: [Prop] = [], _ raw: [Key]) {
        let resolved = raw.map { Key(pose: $0.pose.resolved(front: front), hold: $0.hold, move: $0.move) }
        let cycle = max(0.1, resolved.reduce(0) { $0 + $1.hold + $1.move })
        self.keys = resolved
        self.front = front
        self.continuous = continuous
        self.props = props
        self.cycle = cycle
        self.bounds = FigureAnimation.measure(resolved, cycle: cycle, continuous: continuous, front: front, props: props)
    }

    func pose(at time: Double) -> Pose { Self.pose(keys, cycle: cycle, continuous: continuous, at: time) }

    func skeleton(at time: Double, female: Bool) -> Skeleton {
        var p = pose(at: time)
        // Gentle breathing so holds never look frozen.
        p.head += 1.3 * sin(time * 2 * .pi / 3.4 + 0.8)
        return Rig.solve(p, front: front, female: female)
    }

    /// Quintic smootherstep: zero velocity and acceleration at both ends.
    private static func ease(_ u: Double) -> Double { u * u * u * (u * (u * 6 - 15) + 10) }

    private static func pose(_ keys: [Key], cycle: Double, continuous: Bool, at time: Double) -> Pose {
        var t = time.truncatingRemainder(dividingBy: cycle)
        if t < 0 { t += cycle }
        for (i, key) in keys.enumerated() {
            if t < key.hold { return key.pose }
            t -= key.hold
            if t < key.move {
                let next = keys[(i + 1) % keys.count].pose
                let u = t / key.move
                if continuous { return Pose.lerp(key.pose, next, u) }
                let lag = min(1, max(0, (u - 0.12) / 0.88))
                return Pose.lerp(key.pose, next, ease(u), follow: ease(lag))
            }
            t -= key.move
        }
        return keys[0].pose
    }

    private static func measure(_ keys: [Key], cycle: Double, continuous: Bool, front: Bool, props: [Prop]) -> CGRect {
        var minX = Double.infinity, minY = Double.infinity
        var maxX = -Double.infinity, maxY = -Double.infinity
        func add(_ p: CGPoint, _ r: Double) {
            minX = min(minX, p.x - r); maxX = max(maxX, p.x + r)
            minY = min(minY, p.y - r); maxY = max(maxY, p.y + r)
        }
        for i in 0..<48 {
            let s = Rig.solve(pose(keys, cycle: cycle, continuous: continuous, at: cycle * Double(i) / 48), front: front, female: true)
            s.points.forEach { add($0, 4) }
            add(s.head, Rig.headRadius + 4)
        }
        for prop in props {
            switch prop {
            case .ground(let y): maxY = max(maxY, y + 3)
            case .bar(let p, _): add(p, 4)
            case .box(let r):
                add(CGPoint(x: r.minX, y: r.minY), 1); add(CGPoint(x: r.maxX, y: r.maxY), 1)
            case .parallelBars(let y, let x1, let x2, let g):
                add(CGPoint(x: x1, y: y), 2); add(CGPoint(x: x2, y: g), 2)
            case .wall(let x, let g):
                add(CGPoint(x: x - 1, y: g), 1); add(CGPoint(x: x + 7, y: g), 1)
            case .parallettes(let x, let y, let g):
                add(CGPoint(x: x - 8, y: y), 1); add(CGPoint(x: x + 8, y: g), 1)
            }
        }
        var rect = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY).insetBy(dx: -5, dy: -5)
        let minSide = 72.0
        if rect.width < minSide { rect = rect.insetBy(dx: -(minSide - rect.width) / 2, dy: 0) }
        if rect.height < minSide { rect = rect.insetBy(dx: 0, dy: -(minSide - rect.height) / 2) }
        return rect
    }
}
