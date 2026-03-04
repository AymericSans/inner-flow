import Foundation
import Observation

/// Single source of truth for all app content.
///
/// Three-tier fallback on every launch (Section 10.2):
///   1. Google Sheets live CSV — fetched asynchronously in the background
///   2. Local cache (Documents/innerflow-cache.json) — used immediately on launch
///   3. Bundled default-data.json — safety net for first launch with no internet
///
/// Views observe the properties via the @Observable macro; SwiftUI reactivity
/// handles any update when fresh data arrives after the UI has already loaded.
@Observable
final class DataService {

    private(set) var exercises: [Exercise] = []
    private(set) var sessions: [SessionPreset] = []
    private(set) var messages: [EncouragingMessage] = []

    private let cacheURL: URL = {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("innerflow-cache.json")
    }()

    // Load the best available data synchronously so the UI is never empty.
    init() {
        let initial = loadFromCache() ?? loadBundledDefault()
        apply(initial)
    }

    // MARK: - Public API

    /// Call on app launch. Silently fetches fresh CSV data in the background;
    /// updates published properties if successful, otherwise keeps current data.
    func loadData() {
        Task {
            do {
                let fresh = try await fetchFromGoogleSheets()
                saveToCache(fresh)
                apply(fresh)
            } catch {
                // Network unavailable or parse failure — cached/default data
                // already applied in init(), nothing more to do.
            }
        }
    }

    // MARK: - Apply AppData → UI models

    private func apply(_ data: AppData) {
        let exerciseMap = Dictionary(uniqueKeysWithValues: data.exercises.map { ($0.id, $0) })

        exercises = data.exercises

        sessions = data.sessions.compactMap { session in
            let entries: [ExerciseEntry] = session.exercises.compactMap { entry in
                guard let exercise = exerciseMap[entry.exerciseId] else { return nil }
                return ExerciseEntry(exercise: exercise, duration: entry.duration)
            }
            guard !entries.isEmpty else { return nil }
            return SessionPreset(
                id: session.id,
                name: session.name,
                subtitle: session.subtitle,
                entries: entries
            )
        }

        messages = data.messages
    }

    // MARK: - Network fetch

    private func fetchFromGoogleSheets() async throws -> AppData {
        async let exercisesText = fetchCSV(from: GoogleSheetsConfig.exercisesURL)
        async let sessionsText  = fetchCSV(from: GoogleSheetsConfig.sessionsURL)
        async let messagesText  = fetchCSV(from: GoogleSheetsConfig.messagesURL)

        let (exCSV, seshCSV, msgCSV) = try await (exercisesText, sessionsText, messagesText)

        return AppData(
            exercises: parseExercisesCSV(exCSV),
            sessions:  parseSessionsCSV(seshCSV),
            messages:  parseMessagesCSV(msgCSV)
        )
    }

    private func fetchCSV(from url: URL) async throws -> String {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return String(data: data, encoding: .utf8) ?? ""
    }

    // MARK: - CSV parsing

    private func parseExercisesCSV(_ csv: String) -> [Exercise] {
        let rows = CSVParser.parse(csv)
        guard rows.count > 1 else { return [] }
        // Expected columns: id, name, description, steps, defaultDuration
        return rows.dropFirst().compactMap { cols in
            guard cols.count >= 5 else { return nil }
            return Exercise(
                id: cols[0],
                name: cols[1],
                description: cols[2],
                steps: CSVParser.parseSteps(cols[3]),
                defaultDuration: Int(cols[4]) ?? 300
            )
        }
    }

    private func parseSessionsCSV(_ csv: String) -> [AppData.Session] {
        let rows = CSVParser.parse(csv)
        guard rows.count > 1 else { return [] }
        // Expected columns: sessionId, sessionName, sessionSubtitle, exerciseId, order, duration
        var order:   [String] = []
        var meta:    [String: (name: String, subtitle: String)] = [:]
        var entries: [String: [AppData.SessionEntry]] = [:]

        for cols in rows.dropFirst() {
            guard cols.count >= 6 else { continue }
            let sid      = cols[0]
            let name     = cols[1]
            let subtitle = cols[2]
            let exId     = cols[3]
            let duration = Int(cols[5]) ?? 300

            if meta[sid] == nil {
                order.append(sid)
                meta[sid]    = (name: name, subtitle: subtitle)
                entries[sid] = []
            }
            entries[sid]?.append(AppData.SessionEntry(exerciseId: exId, duration: duration))
        }

        return order.compactMap { sid in
            guard let m = meta[sid], let e = entries[sid] else { return nil }
            return AppData.Session(id: sid, name: m.name, subtitle: m.subtitle, exercises: e)
        }
    }

    private func parseMessagesCSV(_ csv: String) -> [EncouragingMessage] {
        let rows = CSVParser.parse(csv)
        guard rows.count > 1 else { return [] }
        // Expected columns: id, text
        return rows.dropFirst().compactMap { cols in
            guard cols.count >= 2, let id = Int(cols[0]) else { return nil }
            return EncouragingMessage(id: id, text: cols[1])
        }
    }

    // MARK: - Cache

    private func saveToCache(_ data: AppData) {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        try? encoded.write(to: cacheURL, options: .atomic)
    }

    private func loadFromCache() -> AppData? {
        guard let data = try? Data(contentsOf: cacheURL) else { return nil }
        return try? JSONDecoder().decode(AppData.self, from: data)
    }

    private func loadBundledDefault() -> AppData {
        guard
            let url    = Bundle.main.url(forResource: "default-data", withExtension: "json"),
            let data   = try? Data(contentsOf: url),
            let appData = try? JSONDecoder().decode(AppData.self, from: data)
        else { return .empty }
        return appData
    }
}
