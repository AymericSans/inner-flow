import SwiftUI

struct SessionDetailView: View {
    let preset: SessionPreset

    @State private var items: [SessionItem]
    @State private var showingSession = false

    init(preset: SessionPreset) {
        self.preset = preset
        self._items = State(initialValue: preset.entries.map {
            SessionItem(exercise: $0.exercise, duration: $0.duration)
        })
    }

    private var totalDuration: Int {
        items.reduce(0) { $0 + $1.duration } + 60
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Exercise rows card
                VStack(spacing: 0) {
                    ForEach(Array($items.enumerated()), id: \.element.id) { index, $item in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.exercise.name)
                                    .font(.body)
                                Text("Swipe to adjust")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                            Spacer()
                            DurationAdjuster(duration: $item.duration)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 14)

                        if index < items.count - 1 {
                            Divider()
                                .padding(.leading)
                        }
                    }
                }
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)

                // Closing step note
                Label("Hands on Dan Tien — 1 min closing step always appended", systemImage: "plus.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)

                // Total card
                HStack {
                    Text("Total")
                        .fontWeight(.medium)
                    Spacer()
                    Text(totalDuration.formattedDuration)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.2), value: totalDuration)
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
            }
            .padding()
            .padding(.bottom, 80)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(preset.name)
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
                    Text("Start Session")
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
            ActiveSessionView(items: makeSessionItems(), sessionName: preset.name)
        }
    }

    private func makeSessionItems() -> [SessionItem] {
        var all = items
        all.append(SessionItem(exercise: ExerciseData.closingStep, duration: 60))
        return all
    }
}
