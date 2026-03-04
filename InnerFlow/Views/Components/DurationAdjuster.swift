import SwiftUI

struct DurationAdjuster: View {
    @Binding var duration: Int // seconds

    var body: some View {
        HStack(spacing: 10) {
            Button {
                duration = max(duration - 60, 60)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                Image(systemName: "minus")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 30, height: 30)
                    .background(Color(.systemFill))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Text(duration.formattedDuration)
                .font(.body.monospacedDigit())
                .fontWeight(.medium)
                .frame(minWidth: 48)
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.15), value: duration)

            Button {
                duration = min(duration + 60, 3600)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                Image(systemName: "plus")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 30, height: 30)
                    .background(Color(.systemFill))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }
}
