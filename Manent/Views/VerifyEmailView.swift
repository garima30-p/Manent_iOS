import SwiftUI

struct VerifyEmailView: View {
    @Environment(ManentStore.self) private var store
    let email: String
    @State private var code = ""
    @State private var status: String?
    @FocusState private var focused: Bool

    var body: some View {
        EmailLayout(title: "Verify Your Email", subtitle: "Enter the 6-digit code we sent to\n\(email).") {
            TextField("6-digit code", text: $code, prompt: Text(""))
                .keyboardType(.numberPad).textContentType(.oneTimeCode)
                .focused($focused)
                .onChange(of: code) { _, value in
                    code = String(value.filter { "0123456789".contains($0) }.prefix(6))
                    status = nil
                }
                .modifier(EntryField())
        } controls: {
            Button("Verify and Continue") {
                if !store.verifyDemoCode(email: email, code: code) {
                    status = "Incorrect verification code."
                }
            }
            .buttonStyle(EntryButtonStyle(color: indigo, foreground: .white))
            .disabled(code.count != 6)
            .padding(.leading, 4).padding(.trailing, 12)
            Button("Resend Code") {
                guard store.requestDemoCode(email: email) else { return }
                code = ""
                status = "Demo code resent."
                focused = true
            }
            .frame(minHeight: 50)
            if let status {
                Text(status).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .onAppear { focused = true }
    }
}

#Preview {
    NavigationStack {
        VerifyEmailView(email: "demo@example.com")
            .appDestinations()
    }
    .environment(ManentStore())
}
