import SwiftUI

struct ExercisesTabView: View {
    @Environment(DataService.self) private var dataService
    @Namespace private var namespace

    private var sortedExercises: [Exercise] {
        dataService.exercises.sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            List(sortedExercises) { exercise in
                NavigationLink(value: exercise) {
                    ExerciseRowView(exercise: exercise)
                }
                .matchedTransitionSource(id: exercise.id, in: namespace)
            }
            .contentMargins(.top, 24, for: .scrollContent)
            .navigationTitle("Exercises")
            .navigationDestination(for: Exercise.self) { exercise in
                ExerciseDetailView(exercise: exercise)
                    .navigationTransition(.zoom(sourceID: exercise.id, in: namespace))
            }
            .appearanceToolbar()
        }
    }
}

private struct ExerciseRowView: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exercise.name)
                .font(.body)
                .fontWeight(.medium)
            Text(exercise.defaultDuration.formattedDuration)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
