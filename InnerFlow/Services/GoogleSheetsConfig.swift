import Foundation

enum GoogleSheetsConfig {
    static let exercisesURL = URL(string: "https://docs.google.com/spreadsheets/d/1Asix-B7OFg3yBkzeZz4T8nT57q7UjNWOExTJYbU6XFQ/gviz/tq?tqx=out:csv&sheet=Exercises")!
    static let sessionsURL  = URL(string: "https://docs.google.com/spreadsheets/d/1Asix-B7OFg3yBkzeZz4T8nT57q7UjNWOExTJYbU6XFQ/gviz/tq?tqx=out:csv&sheet=Sessions")!
    static let messagesURL  = URL(string: "https://docs.google.com/spreadsheets/d/1Asix-B7OFg3yBkzeZz4T8nT57q7UjNWOExTJYbU6XFQ/gviz/tq?tqx=out:csv&sheet=Messages")!
}
