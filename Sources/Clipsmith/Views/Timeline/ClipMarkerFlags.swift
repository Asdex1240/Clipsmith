import SwiftUI

struct ClipMarkerFlags: View {
    private static let flagSize = Design.IconSize.clipMarker
    private static let color = Palette.marker

    let clip: Clip
    let pointsPerSecond: Double
    let actions: ClipMarkerActions
    @State private var editingID: ClipMarker.ID?

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(clip.visibleMarkers) { marker in
                flag(for: marker)
            }
        }
    }

    private func offset(of marker: ClipMarker) -> CGFloat {
        let time = clip.timelineTime(forSourceTime: marker.sourceTimeInSeconds)
        return (time - clip.startInSeconds) * pointsPerSecond - Self.flagSize / 2
    }

    private func displayName(of marker: ClipMarker) -> String {
        if marker.name.isEmpty { return localized("marker.default") }
        return marker.name
    }

    private func flag(for marker: ClipMarker) -> some View {
        Image(systemName: "bookmark.fill")
            .font(.system(size: Self.flagSize))
            .foregroundStyle(Self.color)
            .shadow(color: Palette.scrim.opacity(Design.Opacity.scrim), radius: 1)
            .frame(width: Self.flagSize, height: Self.flagSize)
            .contentShape(Rectangle())
            .help(displayName(of: marker))
            .accessibilityLabel(displayName(of: marker))
            .offset(x: offset(of: marker), y: Design.Spacing.hairline)
            .onTapGesture(count: 2) { editingID = marker.id }
            .onTapGesture {
                actions.onSeek(clip.timelineTime(forSourceTime: marker.sourceTimeInSeconds))
            }
            .popover(isPresented: editingBinding(for: marker.id), arrowEdge: .bottom) {
                MarkerEditor(
                    name: nameBinding(for: marker), onDone: { editingID = nil },
                    onDelete: {
                        editingID = nil
                        actions.onRemove(marker.id)
                    })
            }
    }

    private func editingBinding(for id: ClipMarker.ID) -> Binding<Bool> {
        Binding(get: { editingID == id }, set: { if !$0, editingID == id { editingID = nil } })
    }

    private func nameBinding(for marker: ClipMarker) -> Binding<String> {
        Binding(get: { marker.name }, set: { actions.onRename(marker.id, $0) })
    }
}

#Preview {
    var clip = PreviewFixtures.videoClip
    clip.markers = [ClipMarker(sourceTimeInSeconds: clip.sourceStartInSeconds + 1, name: "Hook")]
    return ClipMarkerFlags(
        clip: clip, pointsPerSecond: 40,
        actions: ClipMarkerActions(onSeek: { _ in }, onRename: { _, _ in }, onRemove: { _ in })
    )
    .frame(width: 320, height: 40, alignment: .topLeading)
}
