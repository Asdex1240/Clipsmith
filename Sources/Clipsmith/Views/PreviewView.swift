import SwiftUI

struct PreviewView: View {
    let controller: PlayerController
    let store: ProjectStore
    var proxies: ProxyStore?
    var highlightPreview: HighlightPreviewController?
    var externalPreview: ExternalPreviewController?
    let settings: PreviewSettings
    let onSelectTimeline: () -> Void
    @AppStorage("preview.guides") private var showsGuides = false

    private static let canvasMargin = Design.Spacing.roomy

    var body: some View {
        VStack(spacing: 0) {
            highlightBanner
                .transition(.move(edge: .top).combined(with: .opacity))
            surface
                .overlay { guides }
                .padding(canvasMargin)
                .background(Palette.pasteboard)
            playbackBar
            Divider()
            PreviewOptionsBar(
                controller: controller, store: store, proxies: proxies,
                externalPreview: externalPreview, settings: settings,
                showsGuides: $showsGuides, onSelectTimeline: onSelectTimeline)
        }
        .motion(.easeInOut(duration: Design.Motion.standard), value: controller.mode)
    }

    private var canPlay: Bool {
        switch controller.mode {
        case .timeline: return controller.hasTimeline
        case .highlight: return controller.hasHighlight
        case .source: return !controller.sourceIsStillImage && controller.sourceItem != nil
        }
    }

    @ViewBuilder
    private var playbackBar: some View {
        if canPlay {
            PreviewPlaybackControls(controller: controller, store: store)
                .frame(maxWidth: .infinity)
                .padding(Design.Spacing.regular)
        }
    }

    private var canvasMargin: CGFloat {
        if canvasRenderSize == nil { return 0 }
        return Self.canvasMargin
    }

    @ViewBuilder
    private var guides: some View {
        if showsGuides {
            GuidesOverlay(renderSize: canvasRenderSize)
        }
    }

    private var canvasRenderSize: CGSize? {
        switch controller.mode {
        case .timeline: return controller.timelineOverlay?.renderSize
        case .highlight: return controller.highlightOverlay?.renderSize
        case .source: return nil
        }
    }

    @ViewBuilder
    private var highlightBanner: some View {
        if controller.mode == .highlight, let highlightPreview {
            HStack(spacing: Design.Spacing.regular) {
                Image(systemName: "rectangle.portrait")
                    .foregroundStyle(Palette.highlight)
                    .accessibilityHidden(true)
                Text(highlightTitle(highlightPreview))
                    .font(.subheadline.bold())
                    .lineLimit(1)
                Spacer()
                Button(localized("highlight.preview.close"), action: highlightPreview.close)
            }
            .padding(Design.Spacing.regular)
            .background(Palette.highlight.opacity(Design.Opacity.highlightBackground))
        }
    }

    private func highlightTitle(_ preview: HighlightPreviewController) -> String {
        let name = preview.activeHighlight?.name ?? ""
        return String(format: localized("highlight.preview.title"), name)
    }

    @ViewBuilder
    private var surface: some View {
        switch controller.mode {
        case .timeline:
            timelineSurface
        case .source:
            sourceSurface
        case .highlight:
            highlightSurface
        }
    }

    @ViewBuilder
    private var highlightSurface: some View {
        if controller.hasHighlight {
            PlayerSurface(
                player: controller.player, overlay: controller.highlightOverlay,
                time: controller.highlightTimeInSeconds
            )
            .background(.black)
            .overlay { CanvasMatte(renderSize: canvasRenderSize) }
        } else {
            emptyState("rectangle.portrait", localized("highlight.preview.empty"))
        }
    }

    @ViewBuilder
    private var timelineSurface: some View {
        if controller.hasTimeline {
            PlayerSurface(
                player: controller.player,
                overlay: LiveTextOverlay.timeline(of: store, in: controller),
                time: store.playheadInSeconds
            )
            .background(.black)
            .overlay { CanvasMatte(renderSize: canvasRenderSize) }
            .overlay {
                CanvasDragOverlay(
                    store: store,
                    renderSize: controller.timelineOverlay?.renderSize,
                    visualFrames: controller.visualFrames
                )
            }
        } else {
            emptyState("film.stack", localized("preview.timelineEmpty"))
        }
    }

    @ViewBuilder
    private var sourceSurface: some View {
        if let item = controller.sourceItem {
            if item.kind == .image, let image = NSImage(contentsOf: item.url) {
                Image(nsImage: image).resizable().scaledToFit()
            } else {
                PlayerSurface(player: controller.player).background(.black)
            }
        } else {
            emptyState("play.rectangle", localized("preview.empty"))
        }
    }

    private func emptyState(_ symbol: String, _ message: String) -> some View {
        EmptyStateView(systemImage: symbol, message: message)
            .background(.background.secondary)
    }
}

#Preview {
    PreviewView(
        controller: PlayerController(), store: PreviewFixtures.store(), settings: PreviewSettings(),
        onSelectTimeline: {}
    )
    .frame(width: 640, height: 400)
}
