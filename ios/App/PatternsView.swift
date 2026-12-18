import SwiftUI

struct PatternsView: View {
    @EnvironmentObject var library: Library
    @Environment(\.palette) private var palette
    @State private var editing: Pattern?

    var body: some View {
        NavigationStack {
            List {
                Group {
                Section("Built in") { ForEach(Pattern.presets) { row($0) } }
                Section("Yours") {
                    if library.custom.isEmpty {
                        Text("Make your own rhythm with the + button.").foregroundStyle(.secondary)
                    }
                    ForEach(library.custom) { p in
                        row(p)
                            .swipeActions { actions(p) }
                            .contextMenu { actions(p) }
                    }
                }
                }
                .listRowBackground(palette.card)
            }
            .scrollContentBackground(.hidden)
            .background(palette.background.color)
            .navigationTitle("Patterns")
            .toolbar {
                Button("New pattern", systemImage: "plus") {
                    Task {   // the first one of your own is free
                        if !library.custom.isEmpty { guard await ProStore.shared.allows() else { return } }
                        editing = Pattern(name: "", inhale: 4, holdIn: 0, exhale: 6, holdOut: 0, isCustom: true)
                    }
                }
            }
            .sheet(item: $editing) { PatternEditor(pattern: $0) }
        }
    }

    @ViewBuilder private func actions(_ p: Pattern) -> some View {
        Button("Delete", role: .destructive) { library.delete(p) }
        Button("Edit") { editing = p }.tint(.gray)
    }

    private func row(_ p: Pattern) -> some View {
        Button {
            library.selectedID = p.id
        } label: {
            HStack(spacing: 16) {
                PhaseRing(pattern: p, idle: 0.9, lineWidth: 3).frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(p.title).font(.headline).foregroundStyle(Color.primary)
                    Text("\(p.purpose) · \(p.summary)" as String).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                if library.selectedID == p.id { Image(systemName: "checkmark").foregroundStyle(palette.breath.color).transition(.scale.combined(with: .opacity)) }
            }
        }
        .animation(.snappy, value: library.selectedID)
        .sensoryFeedback(trigger: library.selectedID) { _, _ in library.haptics ? .selection : nil }
        .accessibilityAddTraits(library.selectedID == p.id ? .isSelected : [])
    }
}

struct PatternEditor: View {
    @EnvironmentObject var library: Library
    @Environment(\.dismiss) private var dismiss
    @State var pattern: Pattern

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $pattern.name)
                stepper("Breathe in", $pattern.inhale, min: 1)
                stepper("Hold", $pattern.holdIn, min: 0)
                stepper("Breathe out", $pattern.exhale, min: 1)
                stepper("Hold", $pattern.holdOut, min: 0)
                Text("One breath takes \(pattern.cycle.formatted()) seconds.").foregroundStyle(.secondary)
            }
            .navigationTitle(pattern.name.isEmpty ? L("New pattern") : pattern.name)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        library.upsert(pattern)
                        library.selectedID = pattern.id
                        dismiss()
                    }
                    .disabled(!pattern.isValid)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func stepper(_ title: LocalizedStringKey, _ value: Binding<Double>, min: Double) -> some View {
        Stepper(value: value, in: min...12, step: 0.5) {
            HStack { Text(title); Spacer(); Text("\(value.wrappedValue.formatted()) s").foregroundStyle(.secondary) }
                .accessibilityElement(children: .combine)
        }
    }
}
