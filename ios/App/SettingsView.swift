import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var library: Library
    @Environment(\.palette) private var palette
    @ObservedObject private var pro = ProStore.shared

    var body: some View {
        NavigationStack {
            Form {
                Group {
                if ProStore.canSell {
                    Section { ProRow() } header: { Text(verbatim: pro.plan.name) } footer: { ProFooter() }
                }
                Section {
                    Toggle("Haptics", isOn: $library.haptics)
                } footer: {
                    Text("A tap at each change of breath. Works on iPhone and Mac trackpads.")
                }
                Section {
                    Toggle("Sound", isOn: $library.sound)
                } footer: {
                    Text("A soft tone at each change of breath: higher in, lower out.")
                }
                Section {
                    Toggle("Words with each breath", isOn: $library.words)
                }
                if Health.available {
                    Section {
                        Toggle("Save to Apple Health", isOn: $library.health)
                            .onChange(of: library.health) { _, on in
                                guard on else { return }
                                library.healthDenied = false
                                Task { if !(await Health.authorize()) { library.healthDenied = true; library.health = false } }
                            }
                    } footer: {
                        if library.healthDenied {
                            Text("Airwell can't write to Health. Allow it in the Health app under Sharing, Apps, Airwell.")
                        } else {
                            Text("Each session is saved as Mindful Minutes. Airwell reads nothing from Health.")
                        }
                    }
                }
                Section {
                    Toggle("Daily reminder", isOn: $library.reminderOn)
                    if library.reminderOn {
                        DatePicker("Time", selection: $library.reminderTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    if library.reminderDenied { Text("Notifications are off for Airwell. Turn them on in system Settings.") }
                }
                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 12)], spacing: 12) {
                        ForEach(Palette.presets + [library.customTheme]) { swatch($0) }
                    }
                    .padding(.vertical, 4)
                    if library.themeID == "custom", pro.isPro {
                        picker("Background", \.background)
                        picker("Circle", \.breath)
                        picker("Button", \.accent)
                    }
                } header: {
                    Text("Theme")
                } footer: {
                    if library.themeID == "custom" { Text("Text colours adjust themselves so everything stays readable.") }
                }
                Section {
                    Link("Support", destination: URL(string: "https://airwell.jaybulb.com")!)
                } footer: {
                    Text("Your patterns and history stay on this device.")
                }
                }
                .listRowBackground(palette.card)
            }
            .formStyle(.grouped)
            .tint(palette.accent.color)
            .scrollContentBackground(.hidden)
            #if os(macOS)
            .frame(maxWidth: 640).frame(maxWidth: .infinity)
            #endif
            .background(palette.background.color)
            .navigationTitle("Settings")
            .animation(.smooth, value: library.themeID)
            .sensoryFeedback(trigger: library.themeID) { _, _ in library.haptics ? .selection : nil }
            .sensoryFeedback(trigger: library.haptics) { _, on in on ? .success : nil }
        }
    }

    private func swatch(_ p: Palette) -> some View {
        let picked = library.themeID == p.id
        return Button {
            if p.id == "custom", !picked || !pro.isPro {
                Task { if await pro.allows() { library.themeID = p.id } }
            } else {
                library.themeID = p.id
            }
        } label: {
            ZStack {
                Circle().fill(p.background.color)
                Circle().fill(p.breath.color).scaleEffect(0.55)
                Circle().fill(p.accent.color).frame(width: 12, height: 12).offset(x: 13, y: 13)
                if p.id == "custom" { Image(systemName: "paintpalette.fill").font(.footnote).foregroundStyle(p.breath.ink.color) }
            }
            .frame(width: 48, height: 48)
            .overlay(Circle().strokeBorder(Color.primary.opacity(0.25), lineWidth: 1))
            .padding(3)
            .overlay(Circle().strokeBorder(palette.breath.color, lineWidth: picked ? 3 : 0))
            .frame(minWidth: 52, minHeight: 52)
            .scaleEffect(picked ? 1.06 : 1)
            .animation(.snappy, value: picked)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L(p.name))
        .accessibilityAddTraits(picked ? .isSelected : [])
    }

    private func picker(_ title: LocalizedStringKey, _ key: WritableKeyPath<Palette, RGB>) -> some View {
        ColorPicker(title, selection: Binding(
            get: { library.customTheme[keyPath: key].color },
            set: { library.customTheme[keyPath: key] = RGB($0) }
        ), supportsOpacity: false)
    }
}
