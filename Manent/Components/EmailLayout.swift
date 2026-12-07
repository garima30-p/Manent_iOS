import SwiftUI

struct EmailLayout<Field: View, Controls: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let field: () -> Field
    @ViewBuilder let controls: () -> Controls

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                artwork("EmailSfSymbolEnvelope", width: 60).accessibilityHidden(true)
                Text(title).font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 12)
                Text(subtitle)
                    .font(.subheadline).foregroundStyle(.secondary)
                    .frame(minHeight: 40, alignment: .top)
                    .padding(.top, 8)
                field()
                    .padding(.top, 22)
                VStack(spacing: 14, content: controls)
                    .padding(.top, 22)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .tint(indigo)
    }
}

struct EntryField: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.body)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .background(Color(.secondarySystemGroupedBackground), in: Capsule())
    }
}
