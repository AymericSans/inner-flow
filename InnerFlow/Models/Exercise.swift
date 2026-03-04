import Foundation

struct Exercise: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let description: String
    let steps: [String]
    let defaultDuration: Int // seconds
}
