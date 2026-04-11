import SwiftUI

struct SpoolPainterLogo: View {
    let color: Color

    var body: some View {
        VStack(spacing: -18) {
            logoImage
                .frame(width: 200, height: 125)

            Text("Spool Painter")
                .font(.title2)
                .fontWeight(.bold)
                .offset(x: -15, y: 15)
        }
        .offset(x: 26)
    }

    @ViewBuilder
    private var logoImage: some View {
        let image = Image("spool_logo")
            .resizable()
            .aspectRatio(contentMode: .fit)

        if color == .black {
            // Invert for black color
            image
                .colorInvert()
        } else if color == .white {
            image
        } else {
            image
                .colorMultiply(color)
        }
    }
}
