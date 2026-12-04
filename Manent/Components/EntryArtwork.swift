import SwiftUI

func artwork(_ name: String, width: CGFloat) -> some View {
    Image(name).resizable().scaledToFit().frame(width: width)
}
