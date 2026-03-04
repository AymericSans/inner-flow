import SwiftUI

struct CompletionView: View {
    let onDone: () -> Void
    @Environment(DataService.self) private var dataService
    @State private var message: String = ""

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: 52))
                .foregroundStyle(Color.accentColor.opacity(0.8))
                .padding(.bottom, 32)
                .accessibilityHidden(true)

            Text(message)
                .font(.title3)
                .fontWeight(.light)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 48)
                .lineSpacing(4)

            Spacer()

            Button(action: onDone) {
                Text("Done")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
            }
            .padding(.bottom, 48)
        }
        .onAppear {
            message = dataService.messages.randomElement()?.text
                ?? "Energy flows where attention goes. Well done."
        }
    }
}
