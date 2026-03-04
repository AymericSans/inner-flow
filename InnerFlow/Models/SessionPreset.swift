import Foundation

struct ExerciseEntry: Hashable {
    let exercise: Exercise
    let duration: Int // seconds
}

struct SessionItem: Identifiable {
    let id: UUID
    let exercise: Exercise
    var duration: Int // seconds, mutable for user adjustment

    init(exercise: Exercise, duration: Int) {
        self.id = UUID()
        self.exercise = exercise
        self.duration = duration
    }
}

struct SessionPreset: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let entries: [ExerciseEntry]

    var totalDuration: Int {
        entries.reduce(0) { $0 + $1.duration } + 60 // +1 min closing step
    }

    var exerciseCount: Int { entries.count }
}

extension Int {
    var formattedDuration: String {
        if self < 60 { return "\(self) sec" }
        let minutes = self / 60
        let seconds = self % 60
        if seconds == 0 { return "\(minutes) min" }
        return "\(minutes)m \(seconds)s"
    }
}
