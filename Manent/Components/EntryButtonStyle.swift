import SwiftUI

let indigo = Color(red: 0.30, green: 0.25, blue: 0.88)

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
