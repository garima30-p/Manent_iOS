import PhotosUI
import SwiftUI

struct ProfileView: View {
    @Environment(ManentStore.self) private var store
    @State private var editProfile = false
    @State private var openAccount = false

    private var person: Person? { store.person(store.currentPersonID) }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                identity
                statistics
                group("You") {
                    Button { editProfile = true } label: {
                        row("Name and Title", icon: "person.fill", color: .indigo, value: person?.title)
                    }
                    separator
                    pending("Signature", icon: "rectangle.and.pencil.and.ellipsis", color: .indigo,
                            value: store.settings.signatureAsset == nil ? nil : "Added")
                }
                group("Organization and Minutes") {
                    NavigationLink {
                        Form { LabeledContent("Organization", value: store.workspace.name) }
                            .navigationTitle("Organization")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        row("Organization", icon: "briefcase", color: .cyan, value: store.workspace.name)
                    }
                    separator
                    pending("Letterhead and Logo", icon: "text.page", color: .indigo)
                    separator
                    choice("Format", icon: "list.dash", color: .orange, value: store.minutesFormat,
                           values: ["Corporate (India)", "Board Minutes (SS-1)", "General Minutes"], save: store.setMinutesFormat)
                    separator
                    NavigationLink {
                        List(["English", "English (India)", "Hindi"], id: \.self) { language in
                            Button {
                                store.setMinutesLanguage(language)
                            } label: {
                                HStack {
                                    Text(language)
                                    Spacer()
                                    if store.settings.minutesLanguage == language { Image(systemName: "checkmark") }
                                }
                            }
                        }
                        .navigationTitle("Language")
                        .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        row("Language", icon: "globe", color: .blue, value: store.settings.minutesLanguage)
                    }
                    separator
                    pending("Minutes Studio", icon: "richtext.page", color: .pink)
                }
                audioSettings
                group("Vidur") {
                    NavigationLink {
                        VidurPreview()
                    } label: {
                        row("Vidur", icon: "sparkles", color: .indigo)
                    }
                    separator
                    toggle("Name Speakers After Each Meeting", icon: "person.2.fill", color: .indigo,
                           value: { store.settings.rememberVoices }, save: store.setDemoVoiceMemory)
                }
                group("Integrations") {
                    setting("Apple Calendar", icon: "calendar", color: .red,
                            value: { store.settings.integrations.calendarEnabled }, save: store.setCalendarEnabled)
                    separator
                    setting("Contacts", icon: "person.fill", color: .orange,
                            value: { store.settings.integrations.contactsEnabled }, save: store.setContactsEnabled)
                    separator
                    setting("Notifications", icon: "bell.fill", color: .red,
                            value: { store.settings.notificationPreferences["enabled"] ?? false }, save: store.setNotificationsEnabled)
                }
                group("Privacy and Data") {
                    pending("Lock with Face ID", icon: "lock.fill", color: .indigo)
                    separator
                    setting("iCloud Backup", icon: "icloud", color: .blue,
                            value: { store.settings.backup.enabled }, save: store.setBackupEnabled)
                    separator
                    pending("Export All Minutes", icon: "square.and.arrow.up", color: .indigo)
                    separator
                    pending("Delete All Data", icon: "trash.fill", color: .red)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit Profile", systemImage: "square.and.pencil") { editProfile = true }
            }
        }
        .navigationDestination(isPresented: $editProfile) {
            if let person { ProfileEditor(person: person, photo: store.profilePhoto) }
        }
        .navigationDestination(isPresented: $openAccount) { ProfileAccountView() }
    }

    private var identity: some View {
        VStack(spacing: 3) {
            Button {
                openAccount = true
            } label: {
                ProfileAvatar(name: person?.name ?? store.workspace.name, photo: store.profilePhoto)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "camera.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.indigo)
                            .frame(width: 30, height: 30)
                            .background(Color(.secondarySystemGroupedBackground), in: Circle())
                            .offset(x: 7, y: 2)
                    }
            }
            .accessibilityLabel("Profile photo and account")
            .padding(.bottom, 9)
            Text(person?.profileDisplayName ?? store.workspace.name)
                .font(.title.bold())
            Text([person?.title, store.workspace.name].compactMap { $0 }.joined(separator: " · "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(.top, 4)
    }

    private var statistics: some View {
        HStack(spacing: 8) {
            let count = store.meetings.filter { $0.state != .cancelled }.count
            let time = store.recordings.reduce(0) { $0 + $1.durationSeconds }
            stat(count.formatted(), title: "Meetings", color: .indigo)
            stat(Duration.seconds(time).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)), title: "Recorded", color: .indigo)
            stat(store.actions.filter { $0.status == .open }.count.formatted(), title: "Open actions", color: .orange)
        }
    }

    private var audioSettings: some View {
        group("Audio") {
            NavigationLink {
                List(store.recordings) { recording in
                    LabeledContent(store.meeting(recording.meetingID)?.title ?? "Recording",
                                   value: Duration.seconds(recording.durationSeconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated)))
                }
                .navigationTitle("Recordings on This iPhone")
                .navigationBarTitleDisplayMode(.inline)
            } label: {
                row("Recordings on This iPhone", icon: "waveform", color: .indigo,
                    value: ByteCountFormatter.string(fromByteCount: store.recordings.reduce(0) { $0 + $1.byteCount }, countStyle: .file))
            }
            separator
            choice("Audio Quality", icon: "speaker.wave.2", color: .orange, value: store.audioQuality,
                   values: ["Standard", "High"], save: store.setAudioQuality)
            separator
            toggle("Keep Audio After Minutes", icon: "lock.fill", color: .indigo,
                   value: { store.keepsAudio }, save: store.setKeepsAudio)
            separator
            pending("Test Microphone", icon: "microphone.fill", color: .red)
        }
    }

    private func stat(_ number: String, title: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(number).font(.title2.bold()).foregroundStyle(color)
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 16)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0, content: content)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 26))
        }
    }

    private var separator: some View { Divider().padding(.leading, 72).padding(.trailing, 16) }

    private func badge(_ icon: String, color: Color) -> some View {
        Image(systemName: icon)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 30, height: 30)
            .background(color, in: RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)
    }

    private func row(_ title: String, icon: String, color: Color, value: String? = nil,
                     indicator: String = "chevron.right") -> some View {
        HStack(spacing: 0) {
            badge(icon, color: color).padding(.trailing, 28)
            Text(title).foregroundStyle(.primary)
            Spacer(minLength: 6)
            if let value, !value.isEmpty {
                Text(value).foregroundStyle(.secondary).lineLimit(1).padding(.trailing, 10)
            }
            Image(systemName: indicator).font(.footnote.weight(.medium)).foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private func pending(_ title: String, icon: String, color: Color, value: String? = nil) -> some View {
        row(title, icon: icon, color: color, value: value)
            .accessibilityHint("Unavailable in this demo")
    }

    private func choice(_ title: String, icon: String, color: Color, value: String, values: [String],
                        save: @escaping (String) -> Void) -> some View {
        Menu {
            ForEach(values, id: \.self) { option in
                Button {
                    save(option)
                } label: {
                    if option == value { Label(option, systemImage: "checkmark") } else { Text(option) }
                }
            }
        } label: {
            row(title, icon: icon, color: color, value: value, indicator: "chevron.up.chevron.down")
        }
    }

    private func toggle(_ title: String, icon: String, color: Color, value: @escaping @MainActor () -> Bool,
                        save: @escaping (Bool) -> Void) -> some View {
        Toggle(isOn: Binding(get: { value() }, set: { save($0) })) {
            HStack(spacing: 28) {
                badge(icon, color: color)
                Text(title)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
    }

    private func setting(_ title: String, icon: String, color: Color, value: @escaping @MainActor () -> Bool,
                         save: @escaping (Bool) -> Void) -> some View {
        NavigationLink {
            Form {
                Toggle(title, isOn: Binding(get: { value() }, set: { save($0) }))
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        } label: {
            row(title, icon: icon, color: color, value: value() ? "On" : "Off")
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView()
            .appDestinations()
    }
    .environment(ManentStore())
}
