import SwiftUI

struct SetTypeBadge: View {
    let setType: SetType
    let workingNumber: Int
    let onSelect: (SetType) -> Void

    private var label: String {
        setType.badgeLabel ?? "\(workingNumber)"
    }

    private var tint: Color {
        switch setType {
        case .warmup: return .orange
        case .working: return .primary
        case .drop: return .purple
        case .failure: return .red
        }
    }

    var body: some View {
        Menu {
            ForEach(SetType.allCases) { type in
                Button {
                    onSelect(type)
                } label: {
                    if type == setType {
                        Label(type.displayName, systemImage: "checkmark")
                    } else {
                        Text(type.displayName)
                    }
                }
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(
                    setType == .working ? IronTheme.subtleFill : tint.opacity(0.16),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
        }
        .accessibilityLabel("Set type \(setType.displayName)")
    }
}
