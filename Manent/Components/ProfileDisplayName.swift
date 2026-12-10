import PhotosUI
import SwiftUI

extension Person {
    var profileDisplayName: String {
        [prefix, name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
    }
}

#Preview {
    Text(DemoData.people[0].profileDisplayName)
        .padding()
}
