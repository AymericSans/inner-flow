import ActivityKit
import SwiftUI
import WidgetKit

private let sessionSymbol = "figure.mind.and.body"

struct InnerFlowLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SessionActivityAttributes.self) { context in
            LockScreenLiveActivityView(context: context)
                .activityBackgroundTint(Color.black.opacity(0.6))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.sessionName, systemImage: sessionSymbol)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.exerciseName)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.timerEnd, style: .timer)
                        .font(.callout.monospacedDigit())
                        .multilineTextAlignment(.trailing)
                        .frame(minWidth: 50, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressDotsView(
                        current: context.state.exerciseIndex,
                        total: context.state.totalExercises
                    )
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: sessionSymbol)
                    .foregroundStyle(Color.accentColor)
                    .imageScale(.small)
            } compactTrailing: {
                Text(context.state.timerEnd, style: .timer)
                    .font(.caption2.monospacedDigit())
                    .frame(minWidth: 40, alignment: .trailing)
            } minimal: {
                Image(systemName: sessionSymbol)
                    .foregroundStyle(Color.accentColor)
            }
            .widgetURL(URL(string: "innerflow://active-session"))
        }
    }
}

private struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<SessionActivityAttributes>

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.sessionName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(context.state.exerciseName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text("Exercise \(context.state.exerciseIndex + 1) of \(context.state.totalExercises)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(context.state.timerEnd, style: .timer)
                    .font(.title2.monospacedDigit().weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.trailing)
                ProgressDotsView(
                    current: context.state.exerciseIndex,
                    total: context.state.totalExercises
                )
            }
        }
        .padding()
    }
}

private struct ProgressDotsView: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(total, 1), id: \.self) { index in
                Circle()
                    .fill(index <= current ? Color.white : Color.white.opacity(0.3))
                    .frame(width: 5, height: 5)
            }
        }
    }
}
