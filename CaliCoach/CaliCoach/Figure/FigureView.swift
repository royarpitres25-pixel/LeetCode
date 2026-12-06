import SwiftUI

struct RGB {
    var r: Double, g: Double, b: Double
    init(_ r: Double, _ g: Double, _ b: Double) { self.r = r; self.g = g; self.b = b }
    func scaled(_ k: Double) -> RGB { RGB(r * k, g * k, b * k) }
    var color: Color { Color(red: r, green: g, blue: b) }
}

/// Colors taken from the two reference characters.
struct FigurePalette {
    let skin: RGB
    let hair: RGB
    let top: RGB        // her sports bra (he is shirtless)
    let bottoms: RGB    // his shorts, her leggings
    let trim: RGB       // shorts side stripe
    let eyes: RGB
    let freckles: RGB?

    static func of(_ gender: Gender) -> FigurePalette {
        switch gender {
        case .male:
            FigurePalette(skin: RGB(0.96, 0.80, 0.66), hair: RGB(0.13, 0.16, 0.29), top: RGB(0.96, 0.80, 0.66),
                          bottoms: RGB(0.18, 0.25, 0.43), trim: RGB(0.94, 0.95, 0.97), eyes: RGB(0.16, 0.12, 0.12), freckles: nil)
        case .female:
            FigurePalette(skin: RGB(0.98, 0.85, 0.76), hair: RGB(0.47, 0.29, 0.17), top: RGB(0.11, 0.11, 0.12),
                          bottoms: RGB(0.13, 0.13, 0.15), trim: RGB(0.13, 0.13, 0.15), eyes: RGB(0.33, 0.20, 0.12),
                          freckles: RGB(0.72, 0.47, 0.35))
        }
    }
}

/// Draws one frame of an exercise animation from one camera angle.
struct FigureCanvas: View {
    let kind: AnimationKind
    let gender: Gender
    var time: Double = 0
    /// Camera yaw in degrees; nil uses the exercise's main angle.
    var yaw: Double? = nil

    var body: some View {
        Canvas { context, size in
            FigureRenderer.draw(kind, gender: gender, time: time, yaw: yaw ?? kind.views[0].yaw, in: context, size: size)
        }
        .accessibilityLabel(Text("\(gender.label) coach demonstrating the exercise"))
    }
}

/// Loops an animation on wall-clock time; used for previews outside a workout.
struct FigureLoop: View {
    let kind: AnimationKind
    let gender: Gender
    var yaw: Double? = nil

    var body: some View {
        TimelineView(.animation) { timeline in
            FigureCanvas(kind: kind, gender: gender, time: timeline.date.timeIntervalSinceReferenceDate, yaw: yaw)
        }
    }
}

/// The main angle large, the second angle in a corner inset. Tap the inset to swap; drag the main view to rotate.
struct MultiAngleFigure: View {
    let kind: AnimationKind
    let gender: Gender
    var paused = false
    var insetSize: CGFloat = 104
    var time: (Date) -> Double = { $0.timeIntervalSinceReferenceDate }

    @State private var swapped = false
    @State private var turned = 0.0
    @GestureState private var dragging = 0.0

    var body: some View {
        let views = kind.views
        let main = swapped ? views[1] : views[0]
        let second = swapped ? views[0] : views[1]
        let rotated = turned + dragging != 0

        TimelineView(.animation(minimumInterval: nil, paused: paused)) { timeline in
            let t = time(timeline.date)
            ZStack(alignment: .topLeading) {
                FigureCanvas(kind: kind, gender: gender, time: t, yaw: main.yaw + turned + dragging)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 8)
                            .updating($dragging) { value, state, _ in state = value.translation.width * 0.7 }
                            .onEnded { value in turned += value.translation.width * 0.7 }
                    )
                    .onTapGesture(count: 2) { withAnimation(.snappy) { turned = 0 } }

                Button {
                    withAnimation(.snappy) { swapped.toggle(); turned = 0 }
                } label: {
                    FigureCanvas(kind: kind, gender: gender, time: t, yaw: second.yaw)
                        .padding(4)
                        .frame(width: insetSize, height: insetSize)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(.systemBackground).opacity(0.9)))
                        .overlay(alignment: .bottom) {
                            Text(second.label)
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Capsule().fill(.ultraThinMaterial))
                                .padding(4)
                        }
                        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Show \(second.label.lowercased()) view")
            }
            .overlay(alignment: .bottomTrailing) {
                Label(rotated ? "Double-tap to reset" : "\(main.label) · drag to rotate", systemImage: "rotate.3d")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(.ultraThinMaterial))
            }
        }
    }
}

enum FigureRenderer {
    private struct Prim {
        let depth: Double
        let order: Int
        let draw: () -> Void
    }

    static func draw(_ kind: AnimationKind, gender: Gender, time: Double, yaw: Double, in ctx: GraphicsContext, size: CGSize) {
        let anim = kind.clip
        let frame = AnimationLibrary.frames[kind]!
        let b = frame.rect
        let s = min(size.width / b.width, size.height / b.height)
        let ox = (size.width - b.width * s) / 2 - b.minX * s
        let oy = (size.height - b.height * s) / 2 - b.minY * s

        let phi = yaw * .pi / 180
        let cs = cos(phi), sn = sin(phi)
        /// Unit vector from the figure toward the camera.
        let cam = Vec3(sn, 0, -cs)
        func proj(_ p: Vec3) -> CGPoint {
            let x = p.x - frame.cx
            return CGPoint(x: ox + (x * cs + p.z * sn) * s, y: oy + p.y * s)
        }
        func depth(_ p: Vec3) -> Double { -(p.x - frame.cx) * sn + p.z * cs }
        func facing(_ v: Vec3) -> Double { v.normalized.dot(cam) }

        func ball(_ c: Vec3, _ r: Double, _ color: Color) {
            let p = proj(c)
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - r * s, y: p.y - r * s, width: 2 * r * s, height: 2 * r * s)), with: .color(color))
        }
        /// A capsule tapering from radius `ra` at `a` to `rb` at `b`.
        func capsule(_ a3: Vec3, _ b3: Vec3, _ ra: Double, _ rb: Double, _ color: Color) {
            ball(a3, ra, color)
            ball(b3, rb, color)
            let a = proj(a3), bb = proj(b3)
            let d = bb - a
            let len = Double(hypot(d.x, d.y))
            let pra = ra * s, prb = rb * s
            guard len > abs(pra - prb) + 0.001 else { return }
            let u = d * (1 / len)
            let n = CGPoint(x: -u.y, y: u.x)
            let sn2 = (pra - prb) / len
            let cs2 = (1 - sn2 * sn2).squareRoot()
            let v1 = n * cs2 + u * sn2
            let v2 = n * -cs2 + u * sn2
            var p = Path()
            p.move(to: a + v1 * pra)
            p.addLine(to: bb + v1 * prb)
            p.addLine(to: bb + v2 * prb)
            p.addLine(to: a + v2 * pra)
            p.closeSubpath()
            ctx.fill(p, with: .color(color))
        }
        /// Convex hull of several spheres: torso pieces, props.
        func hullPath(_ balls: [(Vec3, Double)]) -> Path {
            var pts: [CGPoint] = []
            for (c, r) in balls {
                let p = proj(c)
                for i in 0..<14 {
                    let a = Double(i) / 14 * 2 * .pi
                    pts.append(CGPoint(x: p.x + cos(a) * r * s, y: p.y + sin(a) * r * s))
                }
            }
            return Path(convexHull(pts))
        }
        func hull(_ balls: [(Vec3, Double)], _ color: Color) { ctx.fill(hullPath(balls), with: .color(color)) }
        func line(_ pts: [Vec3], _ color: Color, _ width: Double) {
            var path = Path()
            path.move(to: proj(pts[0]))
            pts.dropFirst().forEach { path.addLine(to: proj($0)) }
            ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: max(0.5, width * s), lineCap: .round, lineJoin: .round))
        }

        var prims: [Prim] = []
        func add(_ pts: [Vec3], bias: Double = 0, order: Int = 0, _ draw: @escaping () -> Void) {
            let d = pts.map(depth).reduce(0, +) / Double(max(1, pts.count)) + bias
            prims.append(Prim(depth: d, order: order, draw: draw))
        }

        // MARK: Props (fixed scenery is drawn first; bars are depth-sorted with the body)
        let propColor = Color.gray.opacity(0.55)
        let barColor = Color(white: 0.55)
        let groundY = anim.groundY
        if let g = groundY {
            var path = Path()
            let y = oy + g * s
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
            ctx.stroke(path, with: .color(propColor), lineWidth: max(1.5, 1.2 * s))
        }
        let top = b.minY - 60
        for prop in anim.props {
            switch prop {
            case .ground: break
            case .wall(let x, let g):
                var corners: [(Vec3, Double)] = []
                for xx in [x, x + 6] { for y in [top, g] { for z in [-40.0, 40] { corners.append((Vec3(xx, y, z), 0)) } } }
                ctx.fill(hullPath(corners), with: .color(Color.gray.opacity(0.22)))
            case .box(let r):
                var corners: [(Vec3, Double)] = []
                for x in [r.minX, r.maxX] { for y in [r.minY, r.maxY] { for z in [-10.0, 10] { corners.append((Vec3(x, y, z), 0)) } } }
                let path = hullPath(corners)
                ctx.fill(path, with: .color(Color.gray.opacity(0.28)))
                ctx.stroke(path, with: .color(propColor), lineWidth: max(1, 0.8 * s))
                line([Vec3(r.minX, r.minY, -10), Vec3(r.maxX, r.minY, -10), Vec3(r.maxX, r.minY, 10), Vec3(r.minX, r.minY, 10), Vec3(r.minX, r.minY, -10)], propColor, 0.6)
            case .bar(let p, let g):
                let ends = [-16.0, 16]
                add([Vec3(p.x, p.y, 0)], bias: 1.5, order: -1) { capsule(Vec3(p.x, p.y, -16), Vec3(p.x, p.y, 16), 1.3, 1.3, barColor) }
                for z in ends {
                    let foot = Vec3(p.x, g ?? top, z)
                    add([Vec3(p.x, p.y, z)], bias: 1.5, order: -2) { line([Vec3(p.x, p.y, z), foot], propColor, g == nil ? 0.9 : 1.6) }
                }
            case .parallelBars(let y, let x1, let x2, let g):
                for z in [-7.0, 7] {
                    add([Vec3((x1 + x2) / 2, y, z)], bias: 2, order: -1) {
                        line([Vec3(x1 + 3, y, z), Vec3(x1 + 3, g, z)], propColor, 1.6)
                        line([Vec3(x2 - 3, y, z), Vec3(x2 - 3, g, z)], propColor, 1.6)
                        capsule(Vec3(x1, y, z), Vec3(x2, y, z), 1.3, 1.3, barColor)
                    }
                }
            case .parallettes(let x, let y, let g):
                for z in [-7.0, 7] {
                    add([Vec3(x, y, z)], bias: 2, order: -1) {
                        line([Vec3(x - 5, y, z), Vec3(x - 7, g, z)], propColor, 1.4)
                        line([Vec3(x + 5, y, z), Vec3(x + 7, g, z)], propColor, 1.4)
                        capsule(Vec3(x - 7, y, z), Vec3(x + 7, y, z), 1.2, 1.2, barColor)
                    }
                }
            }
        }

        // MARK: Figure
        let female = gender == .female
        let pal = FigurePalette.of(gender)
        let sk = anim.skeleton(at: time, female: female)
        let body = Body3D.make(sk, front: anim.front, female: female, spread: kind.armSpread, ground: groundY)
        let hipDepth = depth(body.hip)
        /// Parts further from the camera than the body's center are shaded slightly darker.
        func tone(_ c: RGB, _ at: [Vec3]) -> Color {
            let d = at.map(depth).reduce(0, +) / Double(at.count) - hipDepth
            return c.scaled(1 - 0.16 * min(1, max(0, (d - 1) / 6))).color
        }

        // Soft contact shadow, fading as the body lifts off the floor.
        if let g = groundY {
            let pts = (body.points + [body.head]).map(proj)
            let lowest = (body.points + [body.head]).map(\.y).max() ?? g
            let fade = max(0, 1 - max(0, g - lowest) / 30)
            if fade > 0, let minX = pts.map(\.x).min(), let maxX = pts.map(\.x).max() {
                let w = (maxX - minX) + 8 * s
                let c = CGPoint(x: (minX + maxX) / 2, y: oy + g * s)
                let rect = CGRect(x: c.x - w / 2, y: c.y - 1.6 * s, width: w, height: 3.2 * s)
                ctx.fill(Path(ellipseIn: rect), with: .radialGradient(
                    Gradient(colors: [Color.black.opacity(0.22 * fade), Color.black.opacity(0)]),
                    center: c, startRadius: 0, endRadius: w / 2))
            }
        }

        let l = body.lateral, f = body.chest
        let torsoTop = body.hip + body.spine * 28.5
        let ctrl = (body.hip + torsoTop) * 0.5 - f * (body.bend * 2)
        func P(_ t: Double) -> Vec3 { body.hip * ((1 - t) * (1 - t)) + ctrl * (2 * (1 - t) * t) + torsoTop * (t * t) }
        func pair(_ t: Double, _ w: Double, _ r: Double, fwd: Double = 0) -> [(Vec3, Double)] {
            [(P(t) + l * w + f * fwd, r), (P(t) - l * w + f * fwd, r)]
        }

        // Torso
        add([body.hip, P(0.6)]) {
            let skin = pal.skin.color
            if female {
                hull(pair(0.2, 3.9, 4.4) + pair(0.58, 4.2, 4.6), skin)
                hull(pair(0.55, 4.4, 4.6) + pair(0.92, 5.3, 4.0) + [(P(0.8) - f * 1.0, 4.9)], skin)
                let bra = pal.top.color
                hull(pair(0.68, 4.6, 3.9) + pair(0.75, 2.6, 4.6, fwd: 1.6) + pair(0.85, 4.6, 4.1) + [(P(0.77) - f * 1.1, 4.4)], bra)
                for side in [-1.0, 1] {
                    if facing(f) > -0.15 { line([P(0.82) + f * 3.4 + l * (side * 2.6), P(0.99) + l * (side * 3.6)], bra, 1.4) }
                    if facing(-f) > -0.15 { line([P(0.82) - f * 3.8 + l * (side * 2.2), P(0.99) + l * (side * 3.6)], bra, 1.4) }
                }
                hull(pair(0, 5.0, 5.6) + pair(0.2, 4.1, 4.2) + [(P(0.05) - f * 1.8, 5.4)], pal.bottoms.color)
            } else {
                hull(pair(0.17, 4.2, 4.6) + pair(0.5, 4.6, 4.9, fwd: 0.3), skin)
                hull(pair(0.5, 4.6, 4.9) + pair(0.76, 5.2, 5.4, fwd: 1.3) + pair(0.93, 6.4, 4.4) + [(P(0.82) - f * 1.2, 5.6)], skin)
                // Subtle chest and ab definition, only where the front is visible.
                let front = facing(f)
                if front > 0.2 {
                    let shade = pal.skin.scaled(0.86).color.opacity(min(1, (front - 0.2) * 2))
                    line([P(0.66) + f * 5.0 + l * 4.2, P(0.64) + f * 5.6, P(0.66) + f * 5.0 - l * 4.2], shade, 0.45)
                    line([P(0.56) + f * 5.3, P(0.24) + f * 4.6], shade, 0.35)
                }
                hull(pair(0, 4.3, 5.2) + pair(0.2, 4.4, 4.8) + [(P(0.05) - f * 1.4, 5.0)], pal.bottoms.color)
                line([P(0.21) + f * 4.6 + l * 1.0, P(0.19) + f * 4.9, P(0.21) + f * 4.6 - l * 1.0], pal.trim.color.opacity(facing(f) > 0.3 ? 0.9 : 0), 0.4)
            }
        }

        // Arms
        func addArm(_ sh: Vec3, _ el: Vec3, _ hd: Vec3) {
            add([sh, el, hd]) {
                let skin = tone(pal.skin, [sh, el, hd])
                let w = female ? 0.88 : 1.0
                ball(sh, (female ? 2.9 : 3.5), skin)
                capsule(sh, el, 2.4 * w, 1.8 * w, skin)
                capsule(el, hd, 1.8 * w, 1.35 * w, skin)
                ball(hd, 1.9 * w + 0.1, skin)
            }
        }
        addArm(body.shoulderNear, body.elbow, body.hand)
        addArm(body.shoulderFar, body.farElbow, body.farHand)

        // Legs
        func addLeg(_ hp: Vec3, _ kn: Vec3, _ ft: Vec3, _ dir: Vec3, outward: Double) {
            add([hp, kn, ft]) {
                let parts = [hp, kn, ft]
                let skin = tone(pal.skin, parts)
                let shin = (ft - kn).normalized
                let heel = ft - shin * 1.0 - dir * 0.8
                let foot = { capsule(heel, heel + dir * 4.6, 1.5, 1.1, skin) }
                if female {
                    let tights = tone(pal.bottoms, parts)
                    foot()
                    capsule(kn, ft - shin * 0.6, 2.5, 1.7, tights)
                    capsule(hp, kn, 3.7, 2.5, tights)
                } else {
                    foot()
                    capsule(kn, ft, 2.4, 1.65, skin)
                    capsule(hp, kn, 3.5, 2.4, skin)
                    let hem = hp + (kn - hp) * 0.55
                    capsule(hp, hem, 3.9, 3.5, tone(pal.bottoms, parts))
                    let out = l * outward
                    if facing(out) > -0.2 {
                        let side = (out - (kn - hp).normalized * out.dot((kn - hp).normalized)).normalized
                        line([hp + side * 3.6, hem + side * 3.4], pal.trim.color, 0.45)
                    }
                }
            }
        }
        addLeg(body.hipNear, body.knee, body.foot, body.footDir, outward: -1)
        addLeg(body.hipFar, body.farKnee, body.farFoot, body.farFootDir, outward: 1)

        // Head
        let up = body.headUp, fwd = body.headFwd, h = body.head
        add([h], order: 1) {
            let skin = pal.skin.color
            capsule(body.neck - body.spine * 2, h - up * 2.2, 1.9, 1.7, skin)

            let R = Rig.headRadius
            let hair = pal.hair.color
            var parts: [Prim] = []
            func part(_ c: Vec3, bias: Double = 0, _ draw: @escaping () -> Void) {
                parts.append(Prim(depth: depth(c) + bias, order: 0, draw: draw))
            }
            func hairBall(_ c: Vec3, _ r: Double) { part(c) { ball(c, r, hair) } }

            if female {
                hairBall(h + up * 1.2 - fwd * 1.0, R + 0.9)
                hairBall(h - fwd * 2.6 - up * 3.2, R - 0.4)
                for side in [-1.0, 1] {
                    let lock = h + l * (side * 4.4) - up * 3.6 - fwd * 2.0
                    let end = h + l * (side * 4.0) - up * 8.0 - fwd * 2.4
                    part(lock) { capsule(lock, end, 3.2, 2.2, hair) }
                    hairBall(h - fwd * 2.4 - up * 7.0 + l * (side * 2.6), 3.0)
                }
                for (x, len) in [(-2.8, 2.6), (-0.6, 2.0), (1.8, 2.4), (3.6, 2.0)] {
                    let root = h + fwd * 3.0 + up * 3.4 + l * x
                    part(root) { capsule(root, root + fwd * 1.0 - up * len, 2.0, 0.9, hair) }
                }
            } else {
                hairBall(h + up * 1.3 - fwd * 1.1, R + 0.5)
                hairBall(h - fwd * 2.6 - up * 1.6, R - 1.2)
                hairBall(h - fwd * 3.4 - up * 4.0, 2.4)
                for side in [-1.0, 1] { hairBall(h + l * (side * 3.6) + up * 1.8 - fwd * 0.5, 3.6) }
                // Messy fringe: a few short locks falling over the forehead.
                for (x, len) in [(-2.6, 2.2), (-0.4, 2.8), (2.0, 2.0), (3.6, 1.4)] {
                    let root = h + fwd * 3.0 + up * 3.6 + l * x
                    part(root) { capsule(root, root + fwd * 1.2 - up * len + l * 0.5, 1.9, 0.7, hair) }
                }
            }
            for side in [-1.0, 1] {
                let ear = h - fwd * 1.0 + l * (side * (R - 0.9)) - up * 0.6
                part(ear) { ball(ear, 1.3, pal.skin.scaled(0.9).color) }
            }

            let face = h + fwd * 0.7 - up * 0.7
            let nose = face + fwd * (R - 0.6) - up * 1.0
            part(face, bias: -0.3) {
                ball(face, R - 0.4, skin)
                ball(nose, 0.85, skin)
                // Features on the visible side of the face only.
                let blink = time.truncatingRemainder(dividingBy: 3.9) < 0.13
                for side in [-1.0, 1] {
                    let eyeDir = (fwd * 0.86 + l * (0.40 * side) + up * 0.12).normalized
                    let vis = facing(eyeDir)
                    if vis > 0.12 {
                        let p = proj(face + eyeDir * (R - 0.7))
                        let rw = 0.85 * s * max(0.45, vis), rh = (blink ? 0.2 : 1.0) * 0.95 * s
                        ctx.fill(Path(ellipseIn: CGRect(x: p.x - rw, y: p.y - rh, width: 2 * rw, height: 2 * rh)), with: .color(pal.eyes.color))
                        let browDir = (fwd * 0.8 + l * (0.40 * side) + up * 0.5).normalized
                        let brow = face + browDir * (R - 0.6)
                        line([brow - l * 0.8, brow + l * 0.8], pal.hair.color.opacity(0.9), 0.45)
                    }
                    if let fr = pal.freckles {
                        let cheekDir = (fwd * 0.72 + l * (0.55 * side) - up * 0.28).normalized
                        if facing(cheekDir) > 0.2 {
                            for (dx, dy) in [(-0.6, 0.0), (0.5, 0.3), (0.0, -0.5)] {
                                ball(face + cheekDir * (R - 0.5) + l * dx + up * dy, 0.22, fr.color)
                            }
                        }
                    }
                }
                let mouthDir = (fwd * 0.9 - up * 0.45).normalized
                if facing(mouthDir) > 0.2 {
                    let m = face + mouthDir * (R - 0.6)
                    line([m - l * 0.9 - fwd * 0.3, m, m + l * 0.9 - fwd * 0.3], Color.black.opacity(0.35), 0.4)
                }
            }
            for p in parts.sorted(by: { $0.depth > $1.depth }) { p.draw() }
        }

        for p in prims.enumerated().sorted(by: {
            $0.element.depth != $1.element.depth ? $0.element.depth > $1.element.depth
                : ($0.element.order, $0.offset) < ($1.element.order, $1.offset)
        }) {
            p.element.draw()
        }
    }

    /// Andrew's monotone chain convex hull.
    private static func convexHull(_ points: [CGPoint]) -> [CGPoint] {
        let pts = points.sorted { $0.x != $1.x ? $0.x < $1.x : $0.y < $1.y }
        guard pts.count > 2 else { return pts }
        func cross(_ o: CGPoint, _ a: CGPoint, _ b: CGPoint) -> Double {
            Double((a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x))
        }
        var lower: [CGPoint] = [], upper: [CGPoint] = []
        for p in pts {
            while lower.count >= 2 && cross(lower[lower.count - 2], lower[lower.count - 1], p) <= 0 { lower.removeLast() }
            lower.append(p)
        }
        for p in pts.reversed() {
            while upper.count >= 2 && cross(upper[upper.count - 2], upper[upper.count - 1], p) <= 0 { upper.removeLast() }
            upper.append(p)
        }
        return Array(lower.dropLast() + upper.dropLast())
    }
}

private extension Path {
    init(_ polygon: [CGPoint]) {
        self.init()
        guard let first = polygon.first else { return }
        move(to: first)
        polygon.dropFirst().forEach { addLine(to: $0) }
        closeSubpath()
    }
}

#if DEBUG
struct AnimationGalleryView: View {
    @State private var gender: Gender = .male

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 8)], spacing: 8) {
                    ForEach(AnimationKind.allCases) { kind in
                        VStack(spacing: 2) {
                            HStack(spacing: 2) {
                                ForEach(kind.views) { view in
                                    FigureLoop(kind: kind, gender: gender, yaw: view.yaw)
                                }
                            }
                            .frame(height: 90)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                            Text(kind.rawValue).font(.caption2)
                        }
                    }
                }
                .padding(8)
            }
            .toolbar {
                Picker("Gender", selection: $gender) {
                    ForEach(Gender.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
            }
        }
    }
}
#endif
