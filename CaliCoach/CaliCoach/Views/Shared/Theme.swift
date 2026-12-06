import SwiftUI
import AudioToolbox

enum Theme {
    static let accent = Color(red: 1.0, green: 0.42, blue: 0.21)
    static let card = Color(.secondarySystemBackground)
    static let fill = Color(.tertiarySystemFill)
}

extension Level {
    var color: Color {
        switch self {
        case .beginner: .green
        case .intermediate: .orange
        case .advanced: .red
        }
    }
}

extension BMI {
    static func color(_ bmi: Double) -> Color {
        switch bmi {
        case ..<18.5: .blue
        case ..<25: .green
        case ..<30: .orange
        default: .red
        }
    }
}

extension View {
    func cardStyle(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.card))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(isEnabled ? Theme.accent : Color.gray.opacity(0.4)))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

struct LevelBadge: View {
    let level: Level

    var body: some View {
        Text(level.label)
            .font(.caption.bold())
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(level.color.opacity(0.16)))
            .foregroundStyle(level.color)
    }
}

struct AvatarView: View {
    let image: UIImage?
    let name: String
    var size: CGFloat = 36

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [Theme.accent, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Text(initials).font(.system(size: size * 0.4, weight: .bold, design: .rounded)).foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityLabel(Text("Profile"))
    }

    private var initials: String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap(\.first).map(String.init).joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }
}

struct ExerciseThumbnail: View {
    let kind: AnimationKind
    let gender: Gender
    var size: CGFloat = 56

    var body: some View {
        FigureCanvas(kind: kind, gender: gender, time: kind.clip.cycle * 0.45)
            .padding(4)
            .frame(width: size, height: size)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.fill))
    }
}

/// Opens YouTube form tutorials for an exercise (YouTube app if installed, otherwise Safari).
struct DemoLink: View {
    let exercise: Exercise
    var onOpen: () -> Void = {}
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            onOpen()
            openURL(exercise.demoURL)
        } label: {
            Label("Watch demo", systemImage: "play.rectangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.red)
        }
        .buttonStyle(.borderless)
        .accessibilityHint("Opens YouTube videos for \(exercise.name)")
    }
}

struct StatTile: View {
    let title: String
    let value: String
    var systemImage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage).foregroundStyle(Theme.accent) }
                Text(title).font(.caption).foregroundStyle(.secondary)
            }
            Text(value).font(.title3.bold()).monospacedDigit()
        }
        .cardStyle(padding: 14)
    }
}

enum Haptics {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func beep() {
        AudioServicesPlaySystemSound(1057)
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
    }
}
