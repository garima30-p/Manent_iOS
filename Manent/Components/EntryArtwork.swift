import SwiftUI

let indigo = Color(red: 0.30, green: 0.25, blue: 0.88)

func artwork(_ name: String, width: CGFloat) -> some View {
    Image(name).resizable().scaledToFit().frame(width: width)
}

#Preview {
    artwork("WelcomeLogoMarkManent", width: 94)
        .padding()
}
