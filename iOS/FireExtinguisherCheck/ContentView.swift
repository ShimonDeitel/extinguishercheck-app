import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var purchases: PurchaseManager
    @State private var showingAdd = false
    @State private var showingSettings = false
    @State private var editingEntry: ExtinguisherEntry?

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.entries) { entry in
                    Button {
                        editingEntry = entry
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.location.isEmpty ? "Untitled" : entry.location)
                                .font(Theme.headingFont)
                                .foregroundStyle(.primary)
                            Text(entry.lastChecked)
                                .font(Theme.bodyFont)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityIdentifier("entryRow_\(entry.id)")
                }
                .onDelete { offsets in
                    store.delete(at: offsets)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Fire Extinguisher Check")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityIdentifier("settingsButton")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityIdentifier("addEntryButton")
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEntrySheet(isPresented: $showingAdd)
            }
            .sheet(item: $editingEntry) { entry in
                AddEntrySheet(isPresented: .constant(true), editing: entry)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $store.showPaywall) {
                PaywallView()
            }
            .overlay {
                if store.entries.isEmpty {
                    ContentUnavailableView("No extinguishers yet", systemImage: "tray", description: Text("Tap + to add your first extinguisher."))
                }
            }
        }
        .tint(Theme.primary)
    }
}

struct AddEntrySheet: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var purchases: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @Binding var isPresented: Bool
    var editing: ExtinguisherEntry?

    @State private var location: String = ""
    @State private var lastChecked: String = ""
    @State private var expiryDate: Date = Date()
    @State private var type: String = ""

    init(isPresented: Binding<Bool>, editing: ExtinguisherEntry? = nil) {
        self._isPresented = isPresented
        self.editing = editing
        if let e = editing { _location = State(initialValue: e.location) }
        if let e = editing { _lastChecked = State(initialValue: e.lastChecked) }
        if let e = editing { _expiryDate = State(initialValue: e.expiryDate) }
        if let e = editing { _type = State(initialValue: e.type) }
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Location", text: $location)
                    .accessibilityIdentifier("addLocationField")
                TextField("Last checked", text: $lastChecked)
                    .accessibilityIdentifier("addLastCheckedField")
                DatePicker("Expiry date", selection: $expiryDate, displayedComponents: .date)
                    .accessibilityIdentifier("addExpiryDateField")
                TextField("Type", text: $type)
                    .accessibilityIdentifier("addTypeField")
            }
            .navigationTitle(editing == nil ? "Add Extinguisher" : "Edit Extinguisher")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false; dismiss() }
                        .accessibilityIdentifier("addCancelButton")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if var e = editing {
                            e.location = location
                            e.lastChecked = lastChecked
                            e.expiryDate = expiryDate
                            e.type = type
                            store.update(e)
                        } else {
                            let entry = ExtinguisherEntry(location: location, lastChecked: lastChecked, expiryDate: expiryDate, type: type)
                            let added = store.add(entry, isPro: purchases.isPro)
                            if !added { return }
                        }
                        isPresented = false
                        dismiss()
                    }
                    .accessibilityIdentifier("addSaveButton")
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
