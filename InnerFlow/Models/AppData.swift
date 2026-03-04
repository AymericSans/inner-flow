import Foundation

/// Codable container for all app content fetched from Google Sheets or
/// loaded from the local cache / bundled fallback.
///
/// Sessions are stored in a normalised form (exerciseId references) so the
/// JSON is compact and matches the CSV source. DataService resolves them into
/// fully populated SessionPreset objects before publishing to the UI.
struct AppData: Codable {

    let exercises: [Exercise]
    let sessions: [Session]
    let messages: [EncouragingMessage]

    // MARK: - Nested serialisation types

    struct Session: Codable {
        let id: String
        let name: String
        let subtitle: String
        let exercises: [SessionEntry]
    }

    struct SessionEntry: Codable {
        let exerciseId: String
        let duration: Int
    }

    // MARK: - Empty sentinel

    static let empty = AppData(exercises: [], sessions: [], messages: [])
}
