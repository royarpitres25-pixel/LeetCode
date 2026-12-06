import CoreGraphics
import Foundation

/// A point or direction in the coach's 3D space.
/// x = forward (the way the figure faces in side-authored clips), y = down (same as the 2D keyframes), z = lateral.
struct Vec3 {
    var x: Double, y: Double, z: Double
    init(_ x: Double, _ y: Double, _ z: Double) { self.x = x; self.y = y; self.z = z }

    static func + (a: Vec3, b: Vec3) -> Vec3 { Vec3(a.x + b.x, a.y + b.y, a.z + b.z) }
    static func - (a: Vec3, b: Vec3) -> Vec3 { Vec3(a.x - b.x, a.y - b.y, a.z - b.z) }
    static func * (a: Vec3, k: Double) -> Vec3 { Vec3(a.x * k, a.y * k, a.z * k) }
    static prefix func - (a: Vec3) -> Vec3 { Vec3(-a.x, -a.y, -a.z) }
    func dot(_ b: Vec3) -> Double { x * b.x + y * b.y + z * b.z }
    var length: Double { dot(self).squareRoot() }
    var normalized: Vec3 { let l = length; return l > 1e-6 ? self * (1 / l) : self }
}

/// Camera angles the coach can be shown from. Yaw turns the camera around the vertical axis.
enum ViewAngle: String, CaseIterable, Identifiable {
    case side, front, back, threeQuarter, threeQuarterBack

    var id: String { rawValue }

    var yaw: Double {
        switch self {
        case .side: 0
        case .front: 90
        case .back: -90
        case .threeQuarter: 40
        case .threeQuarterBack: -40
        }
    }

    var label: String {
        switch self {
        case .side: "Side"
        case .front: "Front"
        case .back: "Back"
        case .threeQuarter: "Angled front"
        case .threeQuarterBack: "Angled back"
        }
    }
}

extension AnimationKind {
    /// The two angles shown for each exercise: the main view first, then the second view.
    var views: [ViewAngle] {
        switch self {
        case .jumpingJacks: [.front, .threeQuarter]
        case .pullup, .deadHang, .scapularPull, .muscleUp: [.back, .side]
        case .hangingKneeRaise, .hangingLegRaise, .skinTheCat, .tuckFrontLever, .tuckBackLever: [.side, .back]
        case .standing, .armCircles, .shoulderRotation, .wristCircles, .squat, .lunge, .pistolSquat: [.side, .front]
        case .handstand, .handstandPushup: [.side, .back]
        case .inclinePushup: [.side, .threeQuarterBack]
        default: [.side, .threeQuarter]
        }
    }

    /// Extra hand width and elbow flare (beyond shoulder width) so grips look right from the front and back.
    var armSpread: (grip: Double, flare: Double) {
        switch self {
        case .pullup, .deadHang, .scapularPull, .hangingKneeRaise, .hangingLegRaise, .muscleUp, .australianRow: (5, 6)
        case .pushup, .kneePushup, .inclinePushup, .mountainClimber: (2.5, 4)
        case .pikePushup, .handstandPushup: (1.5, 3)
        default: (0, 0)
        }
    }
}

/// The 2D skeleton lifted into 3D: near-side limbs at -z, far-side limbs at +z.
struct Body3D {
    var hip, hipNear, hipFar, shoulderNear, shoulderFar, neck, head: Vec3
    var elbow, hand, farElbow, farHand, knee, foot, farKnee, farFoot: Vec3
    /// Unit directions: up the spine, out of the chest, near→far side, top of the head, face, feet.
    var spine, chest, lateral, headUp, headFwd, footDir, farFootDir: Vec3
    var bend: Double

    var points: [Vec3] {
        [hip, hipNear, hipFar, shoulderNear, shoulderFar, neck, elbow, hand, farElbow, farHand, knee, foot, farKnee, farFoot]
    }

    static func shoulderHalf(_ female: Bool) -> Double { female ? 6.2 : 7.5 }
    static func hipHalf(_ female: Bool) -> Double { female ? 5.0 : 4.3 }

    static func make(_ sk: Skeleton, front: Bool, female: Bool, spread: (grip: Double, flare: Double), ground: Double?) -> Body3D {
        let d = sk.torsoDir, n = sk.backNormal, hd = sk.headDir
        if front {
            // Front-authored clip: the 2D x axis is the body's lateral axis.
            func F(_ p: CGPoint) -> Vec3 { Vec3(0, p.y, p.x - 50) }
            func feet(_ f: CGPoint) -> Vec3 { Vec3(0.95, 0, f.x >= sk.hip.x ? 0.3 : -0.3).normalized }
            return Body3D(
                hip: F(sk.hip), hipNear: F(sk.hipNear), hipFar: F(sk.hipFar),
                shoulderNear: F(sk.shoulderNear), shoulderFar: F(sk.shoulderFar), neck: F(sk.neck), head: F(sk.head),
                elbow: F(sk.elbow), hand: F(sk.hand), farElbow: F(sk.farElbow), farHand: F(sk.farHand),
                knee: F(sk.knee), foot: F(sk.foot), farKnee: F(sk.farKnee), farFoot: F(sk.farFoot),
                spine: Vec3(0, d.y, d.x), chest: Vec3(1, 0, 0), lateral: Vec3(0, n.y, n.x),
                headUp: Vec3(0, hd.y, hd.x), headFwd: Vec3(1, 0, 0),
                footDir: feet(sk.foot), farFootDir: feet(sk.farFoot), bend: sk.bend)
        }

        let sh = shoulderHalf(female), hh = hipHalf(female)
        func L(_ p: CGPoint, _ z: Double) -> Vec3 { Vec3(p.x, p.y, z) }
        let sNear = L(sk.shoulderNear, -sh), sFar = L(sk.shoulderFar, sh)

        func arm(_ s: Vec3, _ e: CGPoint, _ h: CGPoint, _ side: Double) -> (Vec3, Vec3) {
            if spread.grip == 0 && spread.flare == 0 { return (L(e, side * sh), L(h, side * sh)) }
            return ik(s, L(h, side * (sh + spread.grip)), pole: L(e, side * (sh + spread.flare)), Rig.upperArm, Rig.forearm)
        }
        let (elbow, hand) = arm(sNear, sk.elbow, sk.hand, -1)
        let (farElbow, farHand) = arm(sFar, sk.farElbow, sk.farHand, 1)

        func footDir(_ knee: CGPoint, _ ankle: CGPoint) -> Vec3 {
            let shin = ankle - knee
            let len = max(0.001, Double(hypot(shin.x, shin.y)))
            let dd = shin * (1 / len)
            let perp = CGPoint(x: dd.y, y: -dd.x)
            var fwd = perp
            if let g = ground, knee.y > g - 4, ankle.y > g - 4 {
                fwd = dd                                   // kneeling: foot lies flat behind the shin
            } else if ground.map({ ankle.y < $0 - 3 }) ?? true {
                fwd = dd * 0.75 + perp * 0.4               // off the floor: pointed toes
            }
            return Vec3(fwd.x, fwd.y, 0).normalized
        }

        return Body3D(
            hip: L(sk.hip, 0), hipNear: L(sk.hipNear, -hh), hipFar: L(sk.hipFar, hh),
            shoulderNear: sNear, shoulderFar: sFar, neck: L(sk.neck, 0), head: L(sk.head, 0),
            elbow: elbow, hand: hand, farElbow: farElbow, farHand: farHand,
            knee: L(sk.knee, -hh), foot: L(sk.foot, -hh), farKnee: L(sk.farKnee, hh), farFoot: L(sk.farFoot, hh),
            spine: Vec3(d.x, d.y, 0), chest: Vec3(-n.x, -n.y, 0), lateral: Vec3(0, 0, 1),
            headUp: Vec3(hd.x, hd.y, 0), headFwd: Vec3(-hd.y, hd.x, 0),
            footDir: footDir(sk.knee, sk.foot), farFootDir: footDir(sk.farKnee, sk.farFoot), bend: sk.bend)
    }

    /// Two-bone IK in 3D; the joint bends toward `pole`.
    static func ik(_ root: Vec3, _ target: Vec3, pole: Vec3, _ l1: Double, _ l2: Double) -> (Vec3, Vec3) {
        let v = target - root
        let d0 = max(0.001, v.length)
        let dist = min(max(d0, abs(l1 - l2) + 0.01), l1 + l2 - 0.01)
        let dh = v * (1 / d0)
        let ca = (l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)
        let sa = max(0, 1 - ca * ca).squareRoot()
        var p = pole - root
        p = p - dh * p.dot(dh)
        let ph = p.length > 1e-4 ? p.normalized : Vec3(0, 0, 0)
        return (root + dh * (l1 * ca) + ph * (l1 * sa), root + dh * dist)
    }
}

/// Fixed framing for a clip, the same from every angle so the coach never jumps in size while rotating.
struct FigureFrame {
    /// Forward (x) position the camera orbits around.
    let cx: Double
    /// Visible area in projected coordinates (x is relative to `cx`).
    let rect: CGRect
}

extension FigureAnimation {
    var groundY: Double? {
        for prop in props { if case .ground(let y) = prop { return y } }
        return nil
    }
}

extension AnimationLibrary {
    static let frames: [AnimationKind: FigureFrame] =
        Dictionary(uniqueKeysWithValues: AnimationKind.allCases.map { ($0, measureFrame($0)) })

    private static func measureFrame(_ kind: AnimationKind) -> FigureFrame {
        let anim = kind.clip
        var pts: [(Vec3, Double)] = []
        for female in [false, true] {
            for i in 0..<48 {
                let sk = anim.skeleton(at: anim.cycle * Double(i) / 48, female: female)
                let b = Body3D.make(sk, front: anim.front, female: female, spread: kind.armSpread, ground: anim.groundY)
                b.points.forEach { pts.append(($0, 4.5)) }
                pts.append((b.head, Rig.headRadius + 4))
            }
        }
        var floor: Double?
        for prop in anim.props {
            switch prop {
            case .ground(let y): floor = y
            case .bar(let p, _):
                pts.append((Vec3(p.x, p.y, -16), 2)); pts.append((Vec3(p.x, p.y, 16), 2))
            case .box(let r):
                for x in [r.minX, r.maxX] { for y in [r.minY, r.maxY] { for z in [-10.0, 10] { pts.append((Vec3(x, y, z), 1)) } } }
            case .parallelBars(let y, let x1, let x2, let g):
                for z in [-7.0, 7] { pts.append((Vec3(x1, y, z), 2)); pts.append((Vec3(x2, g, z), 2)) }
            case .wall(let x, let g):
                pts.append((Vec3(x + 6, g, 0), 1))
            case .parallettes(let x, let y, let g):
                for z in [-7.0, 7] { pts.append((Vec3(x - 8, y, z), 1)); pts.append((Vec3(x + 8, g, z), 1)) }
            }
        }
        let minX = pts.map { $0.0.x - $0.1 }.min() ?? 0
        let maxX = pts.map { $0.0.x + $0.1 }.max() ?? 0
        let cx = (minX + maxX) / 2
        let radius = pts.map { hypot($0.0.x - cx, $0.0.z) + $0.1 }.max() ?? 30
        var minY = pts.map { $0.0.y - $0.1 }.min() ?? 0
        var maxY = pts.map { $0.0.y + $0.1 }.max() ?? 100
        if let floor { maxY = max(maxY, floor + 3) }
        minY = min(minY, maxY - 10)
        var rect = CGRect(x: -radius, y: minY, width: 2 * radius, height: maxY - minY).insetBy(dx: -4, dy: -5)
        let minSide = 72.0
        if rect.width < minSide { rect = rect.insetBy(dx: -(minSide - rect.width) / 2, dy: 0) }
        if rect.height < minSide { rect = rect.insetBy(dx: 0, dy: -(minSide - rect.height) / 2) }
        return FigureFrame(cx: cx, rect: rect)
    }
}
