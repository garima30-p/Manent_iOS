import SwiftUI

struct EmailEntryView: View {
    @Environment(ManentStore.self) private var store
    @State private var email = ""
    @State private var requestedEmail: String?
    @FocusState private var focused: Bool

    private var address: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        EmailLayout(title: "Continue with Email", subtitle: "We’ll email you a 6-digit code.") {
            TextField("Email address", text: $email)
                .keyboardType(.emailAddress).textContentType(.emailAddress)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.go)
                .onSubmit(sendCode)
                .modifier(EntryField())
        } controls: {
            Button("Send Code", action: sendCode)
                .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
                // The Send Code frame has a small leading/trailing inset difference.
                .padding(.leading, 4).padding(.trailing, 12)
                .disabled(!ManentStore.validDemoEmail(address))
        }
        .navigationDestination(item: $requestedEmail) { VerifyEmailView(email: $0) }
        .onAppear { focused = true }
    }

    private func sendCode() {
        guard store.requestDemoCode(email: address) else { return }
        requestedEmail = address
    }
}

#Preview {
    NavigationStack {
        EmailEntryView()
            .appDestinations()
    }
    .environment(ManentStore())
}
