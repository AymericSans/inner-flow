import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    @State private var duration: Int
    @State private var showingSession = false

    init(exercise: Exercise) {
        self.exercise = exercise
        self._duration = State(initialValue: exercise.defaultDuration)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Description
                Text(exercise.description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                // Instructions
                VStack(alignment: .leading, spacing: 14) {
                    Text("Instructions")
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(Array(exercise.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 20, alignment: .trailing)
                            Text(step)
                                .font(.callout)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal)
                    }
                }

                Divider()
                    .padding(.horizontal)

                // Duration adjuster
                VStack(spacing: 10) {
                    Text("Duration")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("Swipe up or down to adjust")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)

                    DurationAdjuster(duration: $duration)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .padding(.top)
            .padding(.bottom, 100) // space for the start button
        }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.large)
        .appearanceToolbar()
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [.clear, Color(.systemBackground)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 24)
                .allowsHitTesting(false)

                Button {
                    showingSession = true
                } label: {
                    Text("Start")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                        .padding(.bottom, 12)
                }
                .background(Color(.systemBackground).ignoresSafeArea())
            }
        }
        .fullScreenCover(isPresented: $showingSession) {
            ActiveSessionView(items: makeSessionItems(), sessionName: exercise.name)
        }
    }

    private func makeSessionItems() -> [SessionItem] {
        [
            SessionItem(exercise: exercise, duration: duration),
            SessionItem(exercise: ExerciseData.closingStep, duration: 60)
        ]
    }
}
