import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("weightUnit") private var weightUnitRaw: String = WeightUnit.pounds.rawValue

    var body: some View {
        NavigationStack {
            Form {
                Section("Units") {
                    Picker("Weight Unit", selection: $weightUnitRaw) {
                        ForEach(WeightUnit.allCases) { unit in
                            Text(unit.displayName).tag(unit.rawValue)
                        }
                    }
                    .pickerStyle(.inline)
                }

                Section("Data & Privacy") {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Stored on Device")
                            Text("Workouts are saved privately with SwiftData on your iPhone.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "internaldrive.fill")
                            .foregroundStyle(IronTheme.accent)
                    }

                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Apple Health Ready")
                            Text("HealthKit sync can be enabled in Xcode Signing & Capabilities.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.red)
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "IronLog")
                    LabeledContent("Version", value: "1.0.0")
                    LabeledContent("Platform", value: "iOS 17+")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
