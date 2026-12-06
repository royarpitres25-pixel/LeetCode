import SwiftUI
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pickerItem: PhotosPickerItem?

    var body: some View {
        let p = store.profile ?? UserProfile()
        ScrollView {
            VStack(spacing: 18) {
                AvatarView(image: store.photo, name: p.name, size: 128)
                    .overlay(Circle().stroke(Theme.accent, lineWidth: 3))
                    .padding(.top, 10)

                HStack(spacing: 10) {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label(store.photo == nil ? "Add photo" : "Change photo", systemImage: "camera.fill")
                    }
                    .buttonStyle(.bordered)
                    if store.photo != nil {
                        Button(role: .destructive) { store.setPhoto(nil) } label: {
                            Label("Remove", systemImage: "trash")
                        }
                        .buttonStyle(.bordered)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Name").font(.caption).foregroundStyle(.secondary)
                    TextField("Your name", text: store.binding(\.name))
                        .font(.title3.weight(.semibold))
                    Divider()
                    Text("Animation coach").font(.caption).foregroundStyle(.secondary)
                    Picker("Gender", selection: store.binding(\.gender)) {
                        ForEach(Gender.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                .cardStyle()

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    StatTile(title: "Level", value: p.level.label, systemImage: "medal.fill")
                    StatTile(title: "BMI", value: String(format: "%.1f · %@", p.bmi, BMI.category(p.bmi)), systemImage: "heart.text.square.fill")
                    StatTile(title: "Height", value: String(format: "%.0f cm", p.heightCm), systemImage: "ruler.fill")
                    StatTile(title: "Weight", value: String(format: "%.1f kg", p.weightKg), systemImage: "scalemass.fill")
                    StatTile(title: "Workouts", value: "\(store.workoutLogs.count)", systemImage: "flame.fill")
                    StatTile(title: "Member since", value: p.createdAt.formatted(.dateTime.month(.abbreviated).year()), systemImage: "calendar")
                }
            }
            .padding(16)
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    store.setPhoto(image)
                }
                pickerItem = nil
            }
        }
    }
}
