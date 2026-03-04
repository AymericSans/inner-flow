import ActivityKit
import SwiftUI
import Combine
import CoreHaptics

// MARK: - View Model

@Observable
final class SessionViewModel {
    private(set) var items: [SessionItem]
    private(set) var currentIndex: Int = 0
    private(set) var remainingSeconds: Int
    private(set) var isComplete: Bool = false
    var isPaused: Bool = false

    private var cancellable: AnyCancellable?
    private var hapticEngine: CHHapticEngine?
    private let sessionName: String
    private var activity: Activity<SessionActivityAttributes>?

    init(items: [SessionItem], sessionName: String = "") {
        self.items = items
        self.sessionName = sessionName
        self.remainingSeconds = items.first?.duration ?? 0
        setupHapticEngine()
    }

    var currentItem: SessionItem { items[currentIndex] }
    var currentNumber: Int { currentIndex + 1 }
    var totalCount: Int { items.count }
    var currentTotalDuration: Int { items[currentIndex].duration }

    // MARK: - Haptic Engine

    private func setupHapticEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            hapticEngine = try CHHapticEngine()
            hapticEngine?.isAutoShutdownEnabled = false
            hapticEngine?.resetHandler = { [weak self] in
                try? self?.hapticEngine?.start()
            }
            try hapticEngine?.start()
        } catch {
            hapticEngine = nil
        }
    }

    // Sustained 2-second buzz + 3 hard transient hits — exercise transition
    private func playTransitionHaptic() {
        guard let engine = hapticEngine,
              CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            fallbackHaptic(count: 5); return
        }

        let full: [CHHapticEventParameter] = [
            .init(parameterID: .hapticIntensity, value: 1.0),
            .init(parameterID: .hapticSharpness, value: 1.0)
        ]

        let events: [CHHapticEvent] = [
            .init(eventType: .hapticContinuous, parameters: full, relativeTime: 0,    duration: 2.0),
            .init(eventType: .hapticTransient,  parameters: full, relativeTime: 0),
            .init(eventType: .hapticTransient,  parameters: full, relativeTime: 0.7),
            .init(eventType: .hapticTransient,  parameters: full, relativeTime: 1.4),
        ]

        guard let pattern = try? CHHapticPattern(events: events, parameters: []),
              let player = try? engine.makePlayer(with: pattern) else { return }
        try? player.start(atTime: CHHapticTimeImmediate)
    }

    // Three long pulses separated by silence — session complete
    private func playCompletionHaptic() {
        guard let engine = hapticEngine,
              CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            fallbackHaptic(count: 3); return
        }

        let full: [CHHapticEventParameter] = [
            .init(parameterID: .hapticIntensity, value: 1.0),
            .init(parameterID: .hapticSharpness, value: 0.4)
        ]

        let events: [CHHapticEvent] = [
            .init(eventType: .hapticContinuous, parameters: full, relativeTime: 0.0, duration: 0.6),
            .init(eventType: .hapticContinuous, parameters: full, relativeTime: 0.9, duration: 0.6),
            .init(eventType: .hapticContinuous, parameters: full, relativeTime: 1.8, duration: 0.6),
        ]

        guard let pattern = try? CHHapticPattern(events: events, parameters: []),
              let player = try? engine.makePlayer(with: pattern) else { return }
        try? player.start(atTime: CHHapticTimeImmediate)
    }

    private func fallbackHaptic(count: Int) {
        Task { @MainActor in
            let gen = UIImpactFeedbackGenerator(style: .heavy)
            gen.prepare()
            for i in 0..<count {
                gen.impactOccurred(intensity: 1.0)
                if i < count - 1 { try? await Task.sleep(for: .milliseconds(120)) }
            }
        }
    }

    // MARK: - Live Activity

    private func makeContentState() -> SessionActivityAttributes.ContentState {
        SessionActivityAttributes.ContentState(
            exerciseName: currentItem.exercise.name,
            exerciseIndex: currentIndex,
            totalExercises: items.count,
            timerEnd: Date().addingTimeInterval(Double(remainingSeconds))
        )
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = SessionActivityAttributes(sessionName: sessionName)
        activity = try? Activity.request(
            attributes: attributes,
            content: ActivityContent(state: makeContentState(), staleDate: nil)
        )
    }

    private func updateLiveActivity() {
        guard let activity else { return }
        let state = makeContentState()
        Task {
            await activity.update(ActivityContent(state: state, staleDate: nil))
        }
    }

    private func endLiveActivity() {
        guard let act = activity else { return }
        activity = nil
        Task {
            await act.end(nil, dismissalPolicy: .immediate)
        }
    }

    // MARK: - Timer

    func start() {
        startLiveActivity()
        cancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, !self.isPaused else { return }
                self.tick()
            }
    }

    func stop() {
        cancellable?.cancel()
        cancellable = nil
        endLiveActivity()
    }

    private func tick() {
        if remainingSeconds > 0 {
            remainingSeconds -= 1
        } else {
            advance()
        }
    }

    func advance() {
        if currentIndex < items.count - 1 {
            playTransitionHaptic()
            currentIndex += 1
            remainingSeconds = items[currentIndex].duration
            updateLiveActivity()
        } else {
            playCompletionHaptic()
            stop()
            isComplete = true
        }
    }

    func adjustDuration(by minutes: Int) {
        let delta = minutes * 60
        items[currentIndex].duration = max(60, items[currentIndex].duration + delta)
        remainingSeconds = max(1, remainingSeconds + delta)
        updateLiveActivity()
    }

    deinit {
        cancellable?.cancel()
    }
}

// MARK: - Active Session View

struct ActiveSessionView: View {
    @State private var viewModel: SessionViewModel
    @State private var showingExitConfirmation = false
    @State private var showingSteps = false
    @Environment(\.dismiss) private var dismiss

    init(items: [SessionItem], sessionName: String = "") {
        self._viewModel = State(initialValue: SessionViewModel(items: items, sessionName: sessionName))
    }

    var body: some View {
        ZStack {
            AnimatedGradientBackground()

            if viewModel.isComplete {
                CompletionView { dismiss() }
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.96)),
                        removal: .opacity
                    ))
            } else {
                sessionContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.isComplete)
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
        .onChange(of: showingExitConfirmation) { _, showing in
            viewModel.isPaused = showing
        }
        .onChange(of: showingSteps) { _, showing in
            viewModel.isPaused = showing
        }
        // Auto-close the steps sheet when the exercise advances
        .onChange(of: viewModel.currentIndex) { _, _ in
            showingSteps = false
        }
        .alert("End session?", isPresented: $showingExitConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("End Session", role: .destructive) { dismiss() }
        } message: {
            Text("Your progress won't be saved.")
        }
        .sheet(isPresented: $showingSteps) {
            StepsSheetView(
                exerciseName: viewModel.currentItem.exercise.name,
                steps: viewModel.currentItem.exercise.steps
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Session Content

    private var sessionContent: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    showingExitConfirmation = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                        .padding(10)
                        .background(Color(.systemFill))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("End session")

                Spacer()

                Text("Exercise \(viewModel.currentNumber) of \(viewModel.totalCount)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            .padding(.top, 16)

            Spacer()

            // Timer
            TimerCircleView(remainingSeconds: viewModel.remainingSeconds)

            // Duration adjustment button group
            HStack(spacing: 0) {
                Button {
                    viewModel.adjustDuration(by: -1)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Text("−")
                        .font(.title2.weight(.regular))
                        .foregroundStyle(.secondary)
                        .frame(width: 56, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Decrease duration")

                Divider()
                    .frame(height: 20)

                Button {
                    viewModel.adjustDuration(by: 1)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Text("+")
                        .font(.title2.weight(.regular))
                        .foregroundStyle(.secondary)
                        .frame(width: 56, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Increase duration")
            }
            .background(Color(.systemFill))
            .clipShape(Capsule())
            .padding(.top, 16)

            Spacer(minLength: 32)
        }
        .safeAreaInset(edge: .bottom) {
            // Exercise name button — fixed at bottom, opens steps sheet
            Button {
                showingSteps = true
            } label: {
                Text(viewModel.currentItem.exercise.name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 12)
            .id(viewModel.currentIndex)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .animation(.easeInOut(duration: 0.4), value: viewModel.currentIndex)
            .background(Color.clear)
        }
    }
}

// MARK: - Steps Sheet

private struct StepsSheetView: View {
    let exerciseName: String
    let steps: [String]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 14) {
                            Text("\(index + 1)")
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(.tertiary)
                                .frame(width: 20, alignment: .trailing)
                                .padding(.top, 1)
                            Text(step)
                                .font(.callout)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(exerciseName)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
