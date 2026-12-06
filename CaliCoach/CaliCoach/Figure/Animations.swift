import CoreGraphics

enum AnimationKind: String, CaseIterable, Identifiable {
    case standing
    case jumpingJacks, armCircles, shoulderRotation, wristCircles, legSwings, highKnees, catCow
    case pushup, kneePushup, inclinePushup, pikePushup, handstandPushup, handstand, benchDips, dips
    case pullup, deadHang, scapularPull, hangingKneeRaise, hangingLegRaise, australianRow, muscleUp
    case squat, lunge, pistolSquat, gluteBridge
    case plank, hollowHold, legRaise, supermanHold, mountainClimber, lSit
    case skinTheCat, tuckFrontLever, tuckBackLever
    case forwardFold, childPose, quadStretch

    var id: String { rawValue }
    var clip: FigureAnimation { AnimationLibrary.clips[self]! }
}

/// Hand-authored keyframes. Coordinates are in a ~100-unit side view, ground at y = 100, figure faces +x.
enum AnimationLibrary {
    static let clips: [AnimationKind: FigureAnimation] =
        Dictionary(uniqueKeysWithValues: AnimationKind.allCases.map { ($0, build($0)) })

    private static let g = 100.0

    private static func L(_ u: Double, _ l: Double) -> Limb { Limb(u, l) }
    private static func T(_ x: Double, _ y: Double, flip: Bool = false) -> Limb { .to(x, y, flip: flip) }
    private static func k(_ pose: Pose, hold: Double = 0, _ move: Double) -> Key { Key(pose: pose, hold: hold, move: move) }

    private static func standing(_ y: Double = 62, arm: Limb = Limb(4, 8), farArm: Limb = Limb(-4, 2)) -> Pose {
        Pose(50, y, arm: arm, farArm: farArm, leg: T(52, 100), farLeg: T(48, 100))
    }

    private static func build(_ kind: AnimationKind) -> FigureAnimation {
        let ground: [Prop] = [.ground(g)]
        switch kind {
        case .standing:
            return FigureAnimation(props: ground, [
                k(standing(), hold: 0.4, 1.4),
                k(Pose(50, 62.6, head: 3, arm: L(6, 11), farArm: L(-2, 4), leg: T(52, 100), farLeg: T(48, 100)), hold: 0.4, 1.4),
            ])

        // MARK: Warm-up
        case .jumpingJacks:
            return FigureAnimation(front: true, props: ground, [
                k(Pose(50, 62, arm: L(12, 6), farArm: L(-12, -6), leg: T(54, 100), farLeg: T(46, 100)), 0.4),
                k(Pose(50, 64.5, arm: L(165, 175), farArm: L(-165, -175), leg: T(68, 100), farLeg: T(32, 100)), 0.4),
            ])
        case .armCircles:
            let angles: [Double] = [0, 90, 180, 270, 360]
            return FigureAnimation(continuous: true, props: ground, angles.enumerated().map { i, a in
                k(standing(arm: L(a, a), farArm: L(a + 180, a + 180)), i == angles.count - 1 ? 0 : 0.35)
            })
        case .shoulderRotation:
            let angles: [Double] = [0, 90, 180, 270, 360]
            return FigureAnimation(continuous: true, props: ground, angles.enumerated().map { i, a in
                k(standing(arm: L(a, a + 150), farArm: L(a - 10, a + 140)), i == angles.count - 1 ? 0 : 0.45)
            })
        case .wristCircles:
            return FigureAnimation(props: ground, [
                k(standing(arm: L(70, 60), farArm: L(75, 55)), 0.35),
                k(standing(arm: L(70, 100), farArm: L(75, 95)), 0.35),
                k(standing(arm: L(70, 125), farArm: L(75, 120)), 0.35),
                k(standing(arm: L(70, 95), farArm: L(75, 90)), 0.35),
            ])
        case .legSwings:
            return FigureAnimation(props: ground, [
                k(Pose(50, 62, arm: L(80, 85), farArm: L(75, 80), leg: L(50, 45), farLeg: T(49, 100)), 0.6),
                k(Pose(50, 62, arm: L(80, 85), farArm: L(75, 80), leg: L(-35, -40), farLeg: T(49, 100)), 0.6),
            ])
        case .highKnees:
            return FigureAnimation(props: ground, [
                k(Pose(50, 61, arm: L(-35, 40), farArm: L(35, 125), leg: L(85, 0), farLeg: T(50, 100)), 0.28),
                k(Pose(50, 61, arm: L(35, 125), farArm: L(-35, 40), leg: T(50, 100), farLeg: L(85, 0)), 0.28),
            ])
        case .catCow:
            return FigureAnimation(props: ground, [
                k(Pose(44.6, 80.2, torso: 112, head: 30, bend: -5, arm: T(70, 100), leg: T(25, 99)), hold: 0.4, 1.4),
                k(Pose(44.6, 79, torso: 108, head: -45, bend: 7, arm: T(70, 100), leg: T(25, 99)), hold: 0.4, 1.4),
            ])

        // MARK: Push
        case .pushup:
            return FigureAnimation(props: ground, [
                k(Pose(45.5, 82.4, torso: 115, arm: T(70, 100), leg: T(11, 100)), hold: 0.25, 0.9),
                k(Pose(46, 92.5, torso: 99, arm: T(70, 100), leg: T(9, 100)), hold: 0.15, 0.8),
            ])
        case .kneePushup:
            return FigureAnimation(props: ground, [
                k(Pose(44.8, 87, torso: 129, arm: T(68, 100), leg: L(-51, -100)), hold: 0.25, 0.9),
                k(Pose(48.6, 94.5, torso: 102, arm: T(68, 100), leg: L(-78, -110)), hold: 0.15, 0.8),
            ])
        case .inclinePushup:
            return FigureAnimation(props: ground + [.box(CGRect(x: 58, y: 75, width: 24, height: 25))], [
                k(Pose(41.2, 68.5, torso: 146, arm: T(66, 75), leg: T(20, 100)), hold: 0.25, 0.9),
                k(Pose(52.7, 80.7, torso: 120.5, arm: T(66, 75), leg: T(20, 100)), hold: 0.15, 0.8),
            ])
        case .pikePushup:
            return FigureAnimation(props: ground, [
                k(Pose(35, 63, torso: 65, arm: T(70, 100), leg: T(26, 100)), hold: 0.25, 1.0),
                k(Pose(38, 64, torso: 45, arm: T(70, 100), leg: T(26, 100)), hold: 0.15, 0.9),
            ])
        case .handstandPushup:
            return FigureAnimation(props: ground + [.wall(x: 62, ground: g)], [
                k(Pose(55, 44, torso: 0, arm: T(55, 100), leg: L(170, 170)), hold: 0.3, 1.2),
                k(Pose(55, 54, torso: 5, arm: T(55, 100), leg: L(170, 170)), hold: 0.2, 1.0),
            ])
        case .handstand:
            return FigureAnimation(props: ground + [.wall(x: 62, ground: g)], [
                k(Pose(55, 44, torso: 0, arm: T(55, 100), leg: L(170, 170)), 1.3),
                k(Pose(55.6, 44.2, torso: 1.5, arm: T(55, 100), leg: L(172, 171)), 1.3),
            ])
        case .benchDips:
            return FigureAnimation(props: ground + [.box(CGRect(x: 10, y: 70, width: 30, height: 30))], [
                k(Pose(48, 68, torso: 195, arm: T(38, 70), leg: T(66, 100)), hold: 0.25, 1.0),
                k(Pose(48, 84, torso: 190, arm: T(38, 70), leg: T(66, 100)), hold: 0.15, 0.8),
            ])
        case .dips:
            return FigureAnimation(props: ground + [.parallelBars(y: 42, from: 30, to: 70, ground: g)], [
                k(Pose(47.6, 39.9, torso: 175, arm: T(50, 42), leg: L(10, -40)), hold: 0.25, 1.0),
                k(Pose(44.8, 54.4, torso: 160, arm: T(50, 42), leg: L(20, -30)), hold: 0.15, 0.8),
            ])

        // MARK: Pull
        case .pullup:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(47, 66.5, torso: 176, arm: T(50, 10), leg: L(15, -25), farLeg: L(10, -35)), hold: 0.3, 1.0),
                k(Pose(44.4, 42.9, torso: 185, arm: T(50, 10), leg: L(25, -20), farLeg: L(20, -30)), hold: 0.3, 1.3),
            ])
        case .deadHang:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(48.5, 66.5, torso: 178, arm: T(50, 10), leg: L(8, -8), farLeg: L(4, -14)), 1.5),
                k(Pose(50.5, 66.3, torso: 181, arm: T(50, 10), leg: L(4, -12), farLeg: L(0, -18)), 1.5),
            ])
        case .scapularPull:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(48.9, 66.5, torso: 178, arm: T(50, 10), leg: L(8, -8)), hold: 0.3, 0.7),
                k(Pose(48.9, 61.5, torso: 178, arm: T(50, 10), leg: L(8, -8)), hold: 0.4, 0.7),
            ])
        case .hangingKneeRaise:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(48.9, 66.5, torso: 178, arm: T(50, 10), leg: L(5, -5)), hold: 0.2, 0.9),
                k(Pose(50, 64, torso: 172, arm: T(50, 10), leg: L(105, 10)), hold: 0.3, 1.1),
            ])
        case .hangingLegRaise:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(48.9, 66.5, torso: 178, arm: T(50, 10), leg: L(3, 3)), hold: 0.2, 1.0),
                k(Pose(52, 64, torso: 165, arm: T(50, 10), leg: L(95, 95)), hold: 0.3, 1.2),
            ])
        case .australianRow:
            return FigureAnimation(props: ground + [.bar(CGPoint(x: 42, y: 57), ground: g)], [
                k(Pose(58.2, 90.6, torso: -104.2, arm: T(42, 57), leg: T(95, 100)), hold: 0.25, 0.9),
                k(Pose(62.3, 80.7, torso: -120.5, arm: T(42, 57), leg: T(95, 100)), hold: 0.3, 1.0),
            ])
        case .muscleUp:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 30), ground: nil)], [
                k(Pose(49, 86.5, torso: 178, arm: T(50, 30), leg: L(10, -20)), hold: 0.4, 1.0),
                k(Pose(44.4, 62.9, torso: 185, arm: T(50, 30), leg: L(25, -15)), 0.6),
                k(Pose(42.6, 46.5, torso: 155, arm: T(50, 30), leg: L(15, -10)), 0.7),
                k(Pose(47.6, 27.9, torso: 175, arm: T(50, 30), leg: L(5, 0)), hold: 0.5, 1.4),
            ])

        // MARK: Legs
        case .squat:
            return FigureAnimation(props: ground, [
                k(standing(arm: L(5, 10), farArm: L(0, 6)), hold: 0.3, 1.0),
                k(Pose(38, 79, torso: 145, arm: L(90, 90), farArm: L(85, 85), leg: T(52, 100), farLeg: T(48, 100)), hold: 0.2, 0.8),
            ])
        case .lunge:
            return FigureAnimation(props: ground, [
                k(Pose(48, 66, arm: L(5, 5), farArm: L(-5, 0), leg: T(64, 100), farLeg: T(30, 100)), hold: 0.3, 1.0),
                k(Pose(46, 80, arm: L(5, 5), farArm: L(-5, 0), leg: T(64, 100), farLeg: T(30, 100)), hold: 0.2, 0.8),
            ])
        case .pistolSquat:
            return FigureAnimation(props: ground, [
                k(Pose(50, 62, arm: L(80, 85), leg: L(25, 25), farLeg: T(50, 100)), hold: 0.3, 1.4),
                k(Pose(40, 86, torso: 140, arm: L(95, 95), leg: L(85, 85), farLeg: T(50, 100)), hold: 0.2, 1.1),
            ])
        case .gluteBridge:
            return FigureAnimation(props: ground, [
                k(Pose(55, 94, torso: -90, arm: T(56, 99), leg: T(76, 100)), hold: 0.2, 0.9),
                k(Pose(50, 79, torso: -53.6, arm: T(56, 99), leg: T(76, 100)), hold: 0.4, 0.9),
            ])

        // MARK: Core
        case .plank:
            return FigureAnimation(props: ground, [
                k(Pose(45.9, 89.9, torso: 104.9, arm: L(0, 90), leg: L(-75, -75)), 1.5),
                k(Pose(45.9, 89.2, torso: 104.2, bend: -0.6, arm: L(0, 90), leg: L(-75.5, -75.5)), 1.5),
            ])
        case .hollowHold:
            return FigureAnimation(props: ground, [
                k(Pose(55, 95, torso: -102, arm: L(-100, -100), leg: L(100, 100)), 1.4),
                k(Pose(55, 95, torso: -103.5, arm: L(-102, -102), leg: L(101.5, 101.5)), 1.4),
            ])
        case .legRaise:
            return FigureAnimation(props: ground, [
                k(Pose(55, 94, torso: -90, arm: L(88, 88), leg: L(95, 95)), hold: 0.2, 1.1),
                k(Pose(55, 94, torso: -90, arm: L(88, 88), leg: L(178, 178)), hold: 0.3, 1.3),
            ])
        case .supermanHold:
            return FigureAnimation(props: ground, [
                k(Pose(45, 95, torso: 100, head: 15, arm: L(100, 100), leg: L(-100, -100)), 1.4),
                k(Pose(45, 95, torso: 102, head: 17, arm: L(102, 102), leg: L(-102, -102)), 1.4),
            ])
        case .mountainClimber:
            return FigureAnimation(props: ground, [
                k(Pose(45.5, 82.4, torso: 115, arm: T(70, 100), leg: L(55, -70), farLeg: T(11, 100)), 0.3),
                k(Pose(45.5, 82.4, torso: 115, arm: T(70, 100), leg: T(11, 100), farLeg: L(55, -70)), 0.3),
            ])
        case .lSit:
            return FigureAnimation(props: ground + [.parallettes(x: 50, y: 88, ground: g)], [
                k(Pose(50, 86, torso: 178, arm: T(50, 88), leg: L(90, 90)), 1.2),
                k(Pose(50, 85.4, torso: 177, arm: T(50, 88), leg: L(88, 88)), 1.2),
            ])

        // MARK: Skills
        case .skinTheCat:
            let bar: [Prop] = [.bar(CGPoint(x: 50, y: 10), ground: nil)]
            let hang = Pose(49, 66.5, torso: 178, arm: T(50, 10), leg: L(10, -20))
            let tuck = Pose(70.7, 56.4, torso: 230, arm: T(50, 10), leg: L(150, 50))
            let inverted = Pose(54, 13, torso: 352, arm: T(50, 10), leg: L(172, 172))
            let german = Pose(51.3, 62.6, torso: 530, arm: T(50, 10), leg: L(355, 345))
            return FigureAnimation(props: bar, [
                k(hang, hold: 0.5, 1.2), k(tuck, 1.0), k(inverted, hold: 0.3, 1.3),
                k(german, hold: 1.0, 1.3), k(inverted, 1.0), k(tuck, 1.2),
            ])
        case .tuckFrontLever:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(77, 39, torso: -90, arm: T(50, 10), leg: L(-135, 90)), 1.3),
                k(Pose(77, 39.6, torso: -91.5, arm: T(50, 10), leg: L(-136, 89)), 1.3),
            ])
        case .tuckBackLever:
            return FigureAnimation(props: [.bar(CGPoint(x: 50, y: 10), ground: nil)], [
                k(Pose(23, 39, torso: 90, arm: T(50, 10), leg: L(45, -90)), 1.3),
                k(Pose(23, 39.6, torso: 91.5, arm: T(50, 10), leg: L(46, -89)), 1.3),
            ])

        // MARK: Cool-down
        case .forwardFold:
            return FigureAnimation(props: ground, [
                k(Pose(46, 62, torso: 58, arm: T(61, 99), leg: T(52, 100), farLeg: T(48, 100)), 2.0),
                k(Pose(46, 62, torso: 64, arm: T(62, 99), leg: T(52, 100), farLeg: T(48, 100)), 2.0),
            ])
        case .childPose:
            return FigureAnimation(props: ground, [
                k(Pose(40, 86, torso: 76.5, head: 5, arm: L(85, 88), leg: T(28, 99)), 2.0),
                k(Pose(40, 85.2, torso: 78, head: 6, arm: L(86, 89), leg: T(28, 99)), 2.0),
            ])
        case .quadStretch:
            return FigureAnimation(props: ground, [
                k(Pose(50, 62, arm: T(45, 63), farArm: L(85, 90), leg: L(0, -165), farLeg: T(50, 100)), 1.8),
                k(Pose(50, 62.4, head: 2, arm: T(45, 63), farArm: L(88, 93), leg: L(1, -166), farLeg: T(50, 100)), 1.8),
            ])
        }
    }
}
