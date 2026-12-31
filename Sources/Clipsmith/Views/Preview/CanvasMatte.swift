import SwiftUI

struct CanvasMatte: View {
    let renderSize: CGSize?

    private static let borderWidth = Design.Stroke.hairline

    var body: some View {
        GeometryReader { proxy in
            if let renderSize, renderSize.width > 0, renderSize.height > 0 {
                let canvas = CanvasGeometry.fittedRect(of: renderSize, in: proxy.size)
                ZStack {
                    surround(of: canvas, in: proxy.size)
                    border(around: canvas)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func surround(of canvas: CGRect, in size: CGSize) -> some View {
        Path { path in
            path.addRect(CGRect(origin: .zero, size: size))
            path.addRect(canvas)
        }
        .fill(Palette.pasteboard, style: FillStyle(eoFill: true))
    }

    private func border(around canvas: CGRect) -> some View {
        let outline = canvas.insetBy(dx: -Self.borderWidth / 2, dy: -Self.borderWidth / 2)
        return Path(outline)
            .stroke(Palette.onMedia.opacity(Design.Opacity.handle), lineWidth: Self.borderWidth)
    }
}

#Preview {
    CanvasMatte(renderSize: CGSize(width: 1080, height: 1920))
        .background(.black)
        .frame(width: 480, height: 300)
}
