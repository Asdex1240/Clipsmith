import SwiftUI

struct MarkerEditor: View {
    private static let width: CGFloat = 220

    @Binding var name: String
    let onDone: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.cozy) {
            Text(localized("marker.title")).font(.headline)
            TextField(localized("marker.name"), text: $name)
                .textFieldStyle(.roundedBorder)
                .onSubmit(onDone)
            Button(localized("marker.delete"), role: .destructive, action: onDelete)
        }
        .padding(Design.Spacing.comfortable)
        .frame(width: Self.width)
    }
}

#Preview {
    @Previewable @State var name = "Intro"
    MarkerEditor(name: $name, onDone: {}, onDelete: {})
}
