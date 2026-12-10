import PhotosUI
import SwiftUI

struct ProfileAvatar: View {
    let name: String
    let photo: Data?

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    Color(red: 0.36, green: 0.34, blue: 0.91)
                    Text(name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                        .font(.largeTitle.weight(.semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: 88, height: 88)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}

#Preview {
    ProfileAvatar(name: "Garima Pant", photo: nil)
        .padding()
}
