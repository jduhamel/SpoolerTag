import SwiftUI

struct CustomSnackbar: View {
    let message: String
    let isVisible: Bool
    var onDismiss: () -> Void

    var body: some View {
        VStack {
            Spacer()

            if isVisible {
                HStack(spacing: 16) {
                    Text("\u{1F4F1}")
                        .font(.title2)

                    Text(message)
                        .foregroundStyle(.white)
                        .font(.body)
                }
                .padding(40)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color(UIColor.systemGray6).opacity(0.9))
                        .colorInvert()
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
                        withAnimation {
                            onDismiss()
                        }
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isVisible)
    }
}
