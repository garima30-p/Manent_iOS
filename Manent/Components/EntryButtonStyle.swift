import SwiftUI

struct EntryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let color: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(isEnabled ? foreground : Color(.tertiaryLabel))
            .background(isEnabled ? color : Color(.quaternarySystemFill), in: Capsule())
            .opacity(configuration.isPressed ? 0.78 : 1)
    }
}

#Preview {
    VStack(spacing: 16) {
        Button("Continue") {}
        Button("Continue") {}
            .disabled(true)
    }
    .buttonStyle(EntryButtonStyle(color: .indigo, foreground: .white))
    .padding()
}
