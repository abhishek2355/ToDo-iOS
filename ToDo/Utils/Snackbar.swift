import SwiftUI
import Combine

struct SnackbarMessage: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String
}

@MainActor
final class SnackbarManager: ObservableObject {
    @Published private(set) var message: SnackbarMessage?

    func show(title: String, systemImage: String = "checkmark.circle.fill") {
        let newMessage = SnackbarMessage(
            title: title,
            systemImage: systemImage
        )
        message = newMessage

        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)

            guard self?.message?.id == newMessage.id else { return }
            self?.message = nil
        }
    }
}

private struct SnackbarHost: ViewModifier {
    @ObservedObject var snackbarManager: SnackbarManager

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message = snackbarManager.message {
                    HStack(spacing: 8) {
                        Image(systemName: message.systemImage)
                        Text(message.title)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.black.opacity(0.85), in: Capsule())
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut, value: snackbarManager.message?.id)
    }
}

extension View {
    func snackbarHost(using manager: SnackbarManager) -> some View {
        modifier(SnackbarHost(snackbarManager: manager))
    }
}
